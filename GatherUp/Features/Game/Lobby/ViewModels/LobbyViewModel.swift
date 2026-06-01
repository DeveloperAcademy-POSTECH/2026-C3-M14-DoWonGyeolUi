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
internal import Combine


// Combine은 시간에 따라 변하는 데이터 스트림을 처리하는 프레임워크
@MainActor
class LobbyViewModel: ObservableObject {
    
    // MARK: User Action
    
    // 방장이 게임 시작 버튼을 누를 때 호출하는 함수
    func triggerGameStart() {
        
        let tiles = createInitialTiles()
        
        sharedTiles = tiles
        
        let packet = GatherUpState(
            currentStatus: .intro,
            flippedTileID: nil,
            redScore: 0,
            blueScore: 0,
            initialTiles: tiles
        )
        
        Task {
            try? await messenger?.send(packet)
        }
        
        isGameStarted = true
    }
    
    private func sendState(value: Int) {
        guard let messenger = messenger else { return }
        
        // 새 규격에 맞춰 구조체 인스턴스 초기화 후 전송
        let statePacket = GatherUpState(
            currentStatus: value == -1 ? .intro : .lobby,
            flippedTileID: nil,
            redScore: 0,
            blueScore: 0,
            initialTiles: nil
        )
        
        Task {
            try? await messenger.send(statePacket)
        }
    }
    
    // 방장이 타일 생성
    private func createInitialTiles() -> [GameTile] {
        var tiles: [GameTile] = []
        
        let colors: [TileColor] =
        Array(repeating: .red, count: 8) +
        Array(repeating: .blue, count: 8)
        
        let shuffled = colors.shuffled()
        
        for color in shuffled {
            tiles.append(
                GameTile(
                    color: color,
                    xOffset: CGFloat.random(in: 80...900),
                    yOffset: CGFloat.random(in: 120...500),
                    rotationAngle: Double.random(in: -45...45)
                )
            )
        }
        
        return tiles
    }
    
    // MARK: Published Properties (State & Routing)
    
    // SharePlay GroupSession을 통해 참여자 간 실시간 동기화되는 게임 상태 값
    // (session-wide shared state)
    @Published var count = 0
    
    // 메인 -> 로비 화면 전환을 제어하는 라우팅 상태
    // true가 되면 NavigationStack에서 화면 전환 발생
    @Published var isSessionActive = false
    
    // 모든 참여자의 화면을 GameView로 동시에 밀어내기 위한 라우팅 플래그
    @Published var isGameStarted = false
    
    // 타일을 공유하기 위한 변수
    @Published var sharedTiles: [GameTile] = []
    
    
    // MARK: Private Dependencies
    
    // SharePlay GroupSession 상태를 관리하는 글로벌 매니저
    private var manager = SharePlayManager.shared
    
    // GroupSession 기반 메시지 송수신을 담당하는 채널 객체
    private var messenger: GroupSessionMessenger?
    
    // Swift Concurrency Task 생명주기를 유지하기 위한 보관소
    private var tasks = Set<Task<Void, Never>>()
    
    // Combine 구독 생명주기 관리
    private var cancellables = Set<AnyCancellable>()
    
    
    // MARK: Session Observation
    func incrementCount() {
        // Optimistic UI:
        // 네트워크 응답과 무관하게 즉시 UI를 업데이트하는 방식
        count += 1
        
        // messenger 안전성 확인
        guard let messenger = messenger else { return }
        
        // 새 규격에 맞춰 구조체 인스턴스 초기화 후 전송
        let statePacket = GatherUpState(
            currentStatus: .lobby,
            flippedTileID: nil,
            redScore: 0,
            blueScore: 0,
            initialTiles: nil
        )
        
        // GroupSession을 통해 모든 참여자에게 상태 전송
        Task {
            try? await messenger.send(statePacket)
        }
    }
    
    init() {
        // SharePlay 세션 연결 상태(isSessionJoined)를 구독
        // 값이 변경될 때마다 sink 실행
        manager.$isSessionJoined
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isJoined in
                guard let self = self else { return }
                
                // SharePlay GroupSession이 정상적으로 연결된 경우만 처리
                if isJoined, let session = self.manager.currentSession {
                    
                    // 해당 GroupSession 기반 메시지 송수신 채널 생성
                    self.setupMessenger(for: session)
                    
                    // UI 라우팅 트리거
                    withAnimation(.easeInOut) {
                        self.isSessionActive = true
                    }
                }
            }
        // Combine 구독 유지 (deinit 방지)
            .store(in: &cancellables)
    }
    
    
    // MARK: Messaging Layer (GroupSession Stream)
    
    // 특정 GroupSession을 기반으로 메시지 송수신 파이프라인 구성
    private func setupMessenger(for session: GroupSession<GatherUpActivity>) {
        let messenger = GroupSessionMessenger(session: session)
        self.messenger = messenger
        
        // GroupSession 메시지 스트림을 지속적으로 수신
        let task = Task {
            for await (message, _) in messenger.messages(of: GatherUpState.self) {
                
                if let tiles = message.initialTiles {
                    self.sharedTiles = tiles
                }
                
                if message.currentStatus == .intro {
                    self.isGameStarted = true
                }
            }
            
            
        }
        
        // Task가 해제되지 않도록 저장
        tasks.insert(task)
        
    }
}
