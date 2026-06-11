//
//  SharePlayManager.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//
//  SharePlay 세션 감지 및 상태 변화 관리 & 앱 전역에서 세션 상태를 공유하는 Manager 클래스 파일

import GroupActivities
import Combine
import Foundation

// MainActor로 설정해 UI와 세션 상태가 항상 메인 스레드에서 안전하게 동작하도록 보장
@MainActor
class SharePlayManager: ObservableObject {
    
    // Singleton 패턴으로 인스턴스를 단 하나만 생성하여 앱 전체에서 동일한 세션 상태를 공유
    static let shared = SharePlayManager()
    
    // 현재 활성화된 SharePlay 세션을 저장하는 변수
    // 앱 전역에서 동일 세션을 참조하기 위한 단일 상태
    @Published var currentSession: GroupSession<GatherUpActivity>?
    
    var myID: UUID? {
        currentSession?.localParticipant.id
    }
   
    @Published private(set) var fixedHostID: UUID?
    
    var isHost: Bool {
        guard let myID else { return false }
        
        if let fixedHostID {
            return myID == fixedHostID
        }
       
        guard let currentSession else { return false }
        return currentSession.activeParticipants.count == 1
    }
    
    func fixHostIfNeeded(_ hostID: UUID) {
        guard fixedHostID == nil else { return }
        fixedHostID = hostID
    }
    
    // SharePlay 세션이 실제로 “참여 완료 상태”인지 나타내는 flag
    // UI 전환 (로비 진입 등)에 사용됨
    @Published var isSessionJoined = false
    
    // Combine 기반 세션 상태 구독을 관리하기 위한 저장소
    // 여러 session.$state 구독을 해제하지 않고 유지하기 위해 필요
    private var cancellables = Set<AnyCancellable>()
    
    // SharePlay 시스템이 생성하는 모든 GroupActivity 세션을 지속적으로 감지하는 루프
    // 앱 실행 중 들어오는 SharePlay 세션을 자동으로 수신 (Task 블록으로 UI 로드와 세션 감지를 동시에 수행)
    private init() {
        Task {
            for await session in GatherUpActivity.sessions() {
                
                // 현재 활성 세션 저장 (앱 전역에서 참조 가능하도록 유지)
                self.currentSession = session
                
                // 세션 상태 변화(state)를 실시간으로 구독 - joined / invalidated 등 시스템 레벨 상태 변화를 감지하기 위함
                session.$state
                    .receive(on: DispatchQueue.main)
                    .sink { [weak self] state in
                        guard let self = self else { return }
                        
                        // GroupSession이 정상적으로 연결(.joined)되었을 때
                        if state == .joined {
                                self.isSessionJoined = true
                        
                            if session.activeParticipants.count == 1 {
                                self.fixHostIfNeeded(session.localParticipant.id)
                                
                                let packet = GatherUpState(
                                    currentStatus: self.currentStatus,
                                    flippedTileID: nil,
                                    redScore: self.redScore,
                                    blueScore: self.blueScore,
                                    initialTiles: nil,
                                    lobbyState: self.lobbyState,
                                    hostID: self.fixedHostID
                                )
                                
                                self.send(packet)
                        
                            }
                        }
                        // 세션이 종료되었거나 시스템에 의해 무효화된 경우
                        // (통화 종료, 강제 종료, 네트워크 끊김 등)
                        else if case .invalidated = state {
                            
                            let myID = session.localParticipant.id
                            self.lobbyState.spectators.removeAll(where: { $0.id == myID })
                            
                            let packet = GatherUpState(
                                currentStatus: self.currentStatus,
                                flippedTileID: nil,
                                redScore: self.redScore,
                                blueScore: self.blueScore,
                                initialTiles: nil,
                                lobbyState: self.lobbyState,
                                hostID: nil
                            )
                            SharePlayManager.shared.send(packet)
                            
                            receiveTask?.cancel()
                            joinRequestTask?.cancel()
                            self.joinRequestTask = nil
                            self.receiveTask = nil
                            self.messenger = nil
                            self.isSessionJoined = false // UI에서 로비/게임 상태 초기화
                            self.currentSession = nil // 이전 세션 참조 제거 (메모리/상태 정리)
                            self.fixedHostID = nil
                        }
                    }
                    .store(in: &self.cancellables)
                
                setupMessenger(for: session)
                session.join()
            }
        }
    }
    
    private var messenger: GroupSessionMessenger?
    private var receiveTask: Task<Void, Never>?
    private var joinRequestTask: Task<Void, Never>?
    
    @Published var currentStatus: GatherUpState.Status = .lobby
    @Published var flippedTileID: UUID?
    @Published var redScore = 0
    @Published var blueScore = 0
    @Published var initialTiles: [GameTile]?
    @Published var lobbyState: LobbyState = .initial
    
    //메신저 생성
    private func setupMessenger(for session: GroupSession<GatherUpActivity>) {
        let messenger = GroupSessionMessenger(session: session)
        self.messenger = messenger
        
        receiveTask?.cancel()
        // GroupSession 메시지 스트림을 지속적으로 수신
        receiveTask = Task {
            for await (message, _) in messenger.messages(of: GatherUpState.self){
                print("로비 상태 수신", message.lobbyState?.slots ?? [])
                self.initialTiles = message.initialTiles
                self.currentStatus = message.currentStatus
                self.flippedTileID = message.flippedTileID
                self.redScore = message.redScore
                self.blueScore = message.blueScore
                if let hostID = message.hostID {
                    self.fixHostIfNeeded(hostID)
                }
                if let lobbyState = message.lobbyState {
                    self.lobbyState = lobbyState
                }
            }
        }
        joinRequestTask?.cancel()
        joinRequestTask = Task {
            for await (request, _) in messenger.messages(of: LobbyJoinRequest.self) {
                
                guard self.isHost else { continue }
                
                if self.lobbyState.isFull {
                    self.lobbyState.addSpectator(LobbySpectator(id: request.player.id))
                }
                
                else {
                    self.lobbyState.addPlayer(request.player)
                }
                
                let packet = GatherUpState(
                    currentStatus: .lobby,
                    flippedTileID: nil,
                    redScore: self.redScore,
                    blueScore: self.blueScore,
                    initialTiles: nil,
                    lobbyState: self.lobbyState,
                    hostID: self.fixedHostID
                )
                self.send(packet)
            }
        }
        
        session.$activeParticipants
            .receive(on: DispatchQueue.main)
            .sink { [weak self] activeParticipants in
                guard let self = self else { return }
                guard self.isHost else { return }
                
                let activeIDs = Set(
                    activeParticipants.map{$0.id} + [session.localParticipant.id]
                )
                let oldSpectatorIDs = self.lobbyState.spectators.map{$0.id}
                let oldPlayerIDs = self.lobbyState.slots.map{ $0.player?.id }
                
                self.lobbyState.spectators.removeAll {
                    spectator in
                    !activeIDs.contains(spectator.id)
                }
                
                for index in
                        self.lobbyState.slots.indices {
                    if let player = self.lobbyState.slots[index].player,
                       !activeIDs.contains(player.id) {
                        self.lobbyState.slots[index].player = nil
                    }
                }
                
                let newSpectatorIDs = self.lobbyState.spectators.map{$0.id}
                let newPlayerIDs = self.lobbyState.slots.map{ $0.player?.id }
                
                guard oldSpectatorIDs != newSpectatorIDs ||
                oldPlayerIDs != newPlayerIDs
                else { return }
                
                let packet = GatherUpState(
                    currentStatus: self.currentStatus,
                    flippedTileID: nil,
                    redScore: self.redScore,
                    blueScore: self.blueScore,
                    initialTiles: nil,
                    lobbyState: self.lobbyState,
                    hostID: self.fixedHostID
                )
                self.send(packet)
            }
            .store(in: &cancellables)
        
    }
    
    //SharePlayManager에 메시지 송신
    func send(_ state: GatherUpState) {
        guard let messenger else {return}
        Task {
            try? await messenger.send(state)
        }
    }
    
    func sendLobbyJoinRequest(_ request: LobbyJoinRequest) {
        guard let messenger else {return}
        Task {
            try? await messenger.send(request)
        }
    }
}
