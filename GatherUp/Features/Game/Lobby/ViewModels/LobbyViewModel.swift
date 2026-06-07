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
    
    @Published var isHost = false
    
    // 방장이 게임 시작 버튼을 누를 때 호출하는 함수
    func triggerGameStart() {
        
        // 본 게임에 쓰일 타일 좌표를 방장이 1회만 계산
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
    
    // 방장이 타일 생성 (800x400 가상 보드판, 정중앙 시작, 16개 타일, 갭 100)
    private func createInitialTiles() -> [GameTile] {
        var tiles: [GameTile] = []
        
        // 타일 16개 롤백: 빨간색 8개, 파란색 8개
        let colors: [TileColor] = Array(repeating: .red, count: 8) + Array(repeating: .blue, count: 8)
        let shuffled = colors.shuffled()
        
        let tileSize: CGFloat = 80
        // 최소 유지 거리를 100으로 롤백
        let minDistance: CGFloat = 100
        
        // 가상 보드판 크기 고정 (800x400) 반영
        let boardWidth: CGFloat = 800
        let boardHeight: CGFloat = 400
        
        // 화면 가장자리 여백 지정
        let minX: CGFloat = tileSize / 2 + 20
        let maxX: CGFloat = boardWidth - (tileSize / 2) - 20
        let minY: CGFloat = tileSize / 2 + 70
        let maxY: CGFloat = boardHeight - (tileSize / 2) - 20
        
        // 가상 보드판의 정중앙 좌표 산출
        let center = CGPoint(x: boardWidth / 2, y: boardHeight / 2)
        
        for (index, color) in shuffled.enumerated() {
            // 첫 번째 타일은 무조건 가상 보드판의 정중앙에 배치
            if index == 0 {
                let randomRotation = Double.random(in: -45...45)
                tiles.append(
                    GameTile(
                        color: color,
                        boardX: center.x,
                        boardY: center.y,
                        rotationAngle: randomRotation
                    )
                )
                continue
            }
            
            
            var isPlaced = false
            // 중앙에 위치한 타일 주변부터 촘촘하게 탐색 시작
            var currentRadius: CGFloat = minDistance
            var globalAttemptCount = 0
            
            // 좌표 중복 배치를 회피하기 위한 제한적 무한 루프 탐색
            while !isPlaced && globalAttemptCount < 5000 {
                var foundSpot = false
                
                for _ in 0..<50 {
                    globalAttemptCount += 1
                    
                    let angle = Double.random(in: 0...(2 * .pi))
                    // 중앙 타일을 덮어쓰지 않도록 minDistance부터 currentRadius 사이를 탐색
                    let radius = CGFloat.random(in: minDistance...currentRadius)
                    
                    var randomX = center.x + radius * cos(angle)
                    var randomY = center.y + radius * sin(angle)
                    
                    // 화면 영역을 벗어나는 경우 한계선 내로 보정
                    randomX = max(minX, min(randomX, maxX))
                    randomY = max(minY, min(randomY, maxY))
                    
                    var isOverlapping = false
                    
                    // 타일 중심간 거리를 유클리드 거리 공식으로 산출하여 최소 거리 침범 확인
                    for existingTile in tiles {
                        let dx = randomX - existingTile.boardX
                        let dy = randomY - existingTile.boardY
                        let distance = sqrt(dx*dx + dy*dy)
                        
                        if distance < minDistance {
                            isOverlapping = true
                            break
                        }
                    }
                    
                    // 겹치지 않는 공간 확보 시 배열에 추가
                    if !isOverlapping {
                        let randomRotation = Double.random(in: -45...45)
                        tiles.append(
                            GameTile(
                                color: color,
                                boardX: randomX,
                                boardY: randomY,
                                rotationAngle: randomRotation
                            )
                        )
                        isPlaced = true
                        foundSpot = true
                        break
                    }
                }
                
                // 공간을 찾지 못할 경우 탐색 반경을 10픽셀씩 미세하게 넓혀가며 밀집 형태 유지
                if !foundSpot {
                    currentRadius += 10
                }
            }
        }
        
        return tiles
    }
    
    // MARK: Published Properties (State & Routing)
   
    
    // SharePlay GroupSession을 통해 참여자 간 실시간 동기화되는 게임 상태 값
    @Published var count = 0
    
    // 메인 -> 로비 화면 전환을 제어하는 라우팅 상태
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
        count += 1
        
        guard let messenger = messenger else { return }
        
        let statePacket = GatherUpState(
            currentStatus: .lobby,
            flippedTileID: nil,
            redScore: 0,
            blueScore: 0,
            initialTiles: nil
        )
        
        Task {
            try? await messenger.send(statePacket)
        }
    }
    
    init() {
        manager.$isSessionJoined
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isJoined in
                guard let self = self else { return }
                
                if isJoined, let session = self.manager.currentSession {
                    self.setupMessenger(for: session)
                    withAnimation(.easeInOut) {
                        self.isSessionActive = true
                    }
                }
            }
            .store(in: &cancellables)
    }
    
    
    // MARK: Messaging Layer (GroupSession Stream)
    
    private func setupMessenger(for session: GroupSession<GatherUpActivity>) {
        let messenger = GroupSessionMessenger(session: session)
        self.messenger = messenger
        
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
        
        tasks.insert(task)
    }
}

//이부분은 아직 걸들면 안되려나..?
struct Player: Identifiable{
    let id = UUID()
    let name: String
    let team: Team?
    //var isReady: Bool = false
    var isConnected: Bool = true
}
enum Team: String, Codable, Equatable{
    case red
    case blue
}
