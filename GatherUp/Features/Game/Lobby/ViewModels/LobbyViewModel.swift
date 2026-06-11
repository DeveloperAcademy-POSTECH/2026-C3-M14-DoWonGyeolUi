//
//  LobbyViewModel.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//
//  SharePlay GroupSession 연결 이후 메시지 송수신을 통해 참여자 간 게임 상태(count)를 동기화하고
//  화면 라우팅을 제어하는 ViewModel
//
//  해당 코드는 기능 검증용이며, 추후 본 게임 구현 시
//  Features/Game/Ingame/ViewModels로 이동하여 확장 가능한 구조로 설계됨
//

import SwiftUI
import GroupActivities
import Combine

// Combine은 시간에 따라 변하는 데이터 스트림을 처리하는 프레임워크
@MainActor
class LobbyViewModel: ObservableObject {
    
    // MARK: Published Properties (State & Routing)
    
    // 메인 -> 로비 화면 전환을 제어하는 라우팅 상태
    @Published var isSessionActive = false
    
    // 모든 참여자의 화면을 GameView로 동시에 밀어내기 위한 라우팅 플래그
    @Published var isGameStarted = false
    
    // 타일 배열을 생성할 유저를 구분하기 위한 Bool값. triggerGameStart()시 지정됨.
    @Published var isHost = false
    
    // SharePlay GroupSession 상태를 관리하는 글로벌 매니저
    private var manager = SharePlayManager.shared
    
    //로비 기본 상태
    @Published var lobbyState: LobbyState
    //닉네임 필드 표시 관리
    @Published var isNicknameInputPresented = false
    
    @Published var isSpectatorEntryModalPresented = false
    
    // MARK: Private Dependencies
    
    // Combine 구독 생명주기 관리
    private var cancellables = Set<AnyCancellable>()
    
    
    // MARK: Session Observation
    
    init() {
        
        self.lobbyState = manager.lobbyState
        
        manager.$isSessionJoined
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isJoined in
                guard let self = self else { return }
                
                if isJoined {
                    withAnimation(.easeInOut) {
                        self.isSessionActive = true
                    }
                }
            }
            .store(in: &cancellables)
        
        //게임 시작 상태 감지
        manager.$currentStatus
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                guard let self = self else { return }
                if status == .intro {
                    self.isGameStarted = true
                }
                else if status == .lobby {
                    self.isGameStarted = false
                }
            }
            .store(in: &cancellables)
        
        manager.$lobbyState
            .receive(on: DispatchQueue.main)
            .sink{ [weak self] state in
                guard let self = self else {return}
                
                
                guard let myID = manager.myID else { return }
                
                let wasSpectator = self.lobbyState.spectators.contains(where: {$0.id == myID})
                let isNowSpectator = state.spectators.contains(where: {$0.id == myID})
                
                self.lobbyState = state
                
                if !wasSpectator && isNowSpectator == true {
                    
                    self.isNicknameInputPresented = false
                    self.isSpectatorEntryModalPresented = true
                }
            }
            .store(in: &cancellables)
        
    }
    
    // MARK: User Action
    
    // 방장이 게임 시작 버튼을 누를 때 호출하는 함수
    func sendGameStart() {
        
        //시작 버튼을 누른 사용자를 임시 호스트로 지정.
        isHost = true
        //호스트는 즉시 인트로로 진입
        isGameStarted = true
        //인트로 진입을 알리는 메시지를 SharePlayManager에 송신.
        let packet = GatherUpState(
            currentStatus: .intro,
            flippedTileID: nil,
            redScore: 0,
            blueScore: 0,
            initialTiles: nil,
            lobbyState: nil,
            hostID: manager.fixedHostID
        )
        SharePlayManager.shared.send(packet)
    }
    func handleLobbyEntry() {
        
        guard let session = manager.currentSession else{return}
        let myID = session.localParticipant.id
        
        lobbyState = manager.lobbyState
        
        guard !lobbyState.slots.contains(where: {$0.player?.id == myID}) else{return}
        guard !lobbyState.spectators.contains(where: {$0.id == myID}) else{return}
        
        if lobbyState.isFull {
            
            let spectator = LobbySpectator(id: myID)
            lobbyState.addSpectator(spectator)
            
            manager.lobbyState = lobbyState
            isSpectatorEntryModalPresented = true
            
            let packet = GatherUpState(
                currentStatus: .lobby,
                flippedTileID: nil,
                redScore: 0,
                blueScore: 0,
                initialTiles: nil,
                lobbyState: lobbyState,
                hostID: manager.fixedHostID
                
            )
            manager.send(packet)
        }
        else {
            isNicknameInputPresented = true
        }
    }
    func confirmNickname(_ nickname: String) {
        guard let session = manager.currentSession else { return }
        
        let myID = session.localParticipant.id
        lobbyState = manager.lobbyState
        
        let player = LobbyPlayer(
            id: myID,
            nickname: nickname
        )
        
        isNicknameInputPresented = false
        
        guard manager.isHost else {
            manager.sendLobbyJoinRequest(LobbyJoinRequest(player: player))
            return
        }
        manager.fixHostIfNeeded(myID)
        
        if lobbyState.isFull {
            
            lobbyState.addSpectator(LobbySpectator(id: myID))
            isSpectatorEntryModalPresented = true
        } else {
            lobbyState.addPlayer(player)
        }
        
        manager.lobbyState = lobbyState
        
        let packet = GatherUpState(
            currentStatus: .lobby,
            flippedTileID: nil,
            redScore: 0,
            blueScore: 0,
            initialTiles: nil,
            lobbyState: lobbyState,
            hostID: manager.fixedHostID
        )
        manager.send(packet)
    }
    
}
