import SwiftUI
internal import Combine
import CoreGraphics
import GroupActivities

// 게임 전반 상태 및 비즈니스 로직 관리 뷰 모델
class GameViewModel: ObservableObject {
    
    private var messenger: GroupSessionMessenger?
    private var receiveTask: Task<Void, Never>?
    
    @Published var tiles: [GameTile] = []
    @Published var timeRemaining: Double = 30.0
    let totalTime: Double = 30.0
    private var timerSubscription: AnyCancellable?
    @Published var isGameOver: Bool = false
    
    // 공유된 재시작 타일 데이터 수신 상태 변수
    @Published var restartRequestedWithTiles: [GameTile]? = nil
    
    var finalRedScore: Int { tiles.filter { $0.color == .red }.count }
    var finalBlueScore: Int { tiles.filter { $0.color == .blue }.count }
    let boardSize = CGSize(width: 800, height: 400)
    
    init() {
        if let session = SharePlayManager.shared.currentSession {
            setupMessenger(session)
        }
    }
    
    // 메모리 해제 및 백그라운드 작업 취소 처리
    deinit {
        receiveTask?.cancel()
        timerSubscription?.cancel()
    }
    
    // 메신저 초기화 및 수신 대기 루프 (순환 참조 방지 처리)
    private func setupMessenger(_ session: GroupSession<GatherUpActivity>) {
        messenger = GroupSessionMessenger(session: session)
        receiveTask = Task { [weak self] in
            guard let messenger = self?.messenger else { return }
            for await (message, _) in messenger.messages(of: GatherUpState.self) {
                guard let self = self else { break }
                
                // 재시작 패킷 수신 처리
                if message.currentStatus == .intro, let newTiles = message.initialTiles {
                    DispatchQueue.main.async {
                        self.restartRequestedWithTiles = newTiles
                    }
                    continue
                }
                
                guard let tileID = message.flippedTileID else { continue }
                
                DispatchQueue.main.async {
                    self.applyRemoteFlip(tileID)
                }
            }
        }
    }
    
    // 원격 타일 뒤집기 적용
    private func applyRemoteFlip(_ id: UUID) {
        if let index = tiles.firstIndex(where: { $0.id == id }) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                tiles[index].color = tiles[index].color.toggled
            }
        }
    }
    
    // 게임 데이터 세팅 및 시작
    func startGame(predefinedTiles: [GameTile]? = nil) {
        if let tiles = predefinedTiles, !tiles.isEmpty {
            self.tiles = tiles
        } else {
            self.tiles = []
        }
        startTimer()
    }
    
    // 타이머 구동
    private func startTimer() {
        timeRemaining = totalTime
        isGameOver = false
        timerSubscription?.cancel()
        
        timerSubscription = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 0.1
                } else {
                    self.timeRemaining = 0
                    self.timerSubscription?.cancel()
                    withAnimation(.easeOut(duration: 0.5)) {
                        self.isGameOver = true
                    }
                }
            }
    }
    
    // 타일 뒤집기 이벤트 송신
    private func sendFlipEvent(_ id: UUID) {
        guard let messenger = messenger else { return }
        let packet = GatherUpState(currentStatus: .playing, flippedTileID: id, redScore: 0, blueScore: 0, initialTiles: nil)
        Task { try? await messenger.send(packet) }
    }
    
    // 로컬 타일 터치 처리 및 이벤트 송신 호출
    func flipTile(id: UUID) {
        guard timeRemaining > 0 else { return }
        if let index = tiles.firstIndex(where: { $0.id == id }) {
            tiles[index].color = tiles[index].color.toggled
        }
        sendFlipEvent(id)
    }
    
    // 재시작 패킷 전송 및 로컬 화면 전환 트리거
    func sendRestartMessage() {
        let newTiles = generateRestartTiles()
        
        let packet = GatherUpState(
            currentStatus: .intro,
            flippedTileID: nil,
            redScore: 0,
            blueScore: 0,
            initialTiles: newTiles
        )
        
        Task {
            try? await messenger?.send(packet)
            
            DispatchQueue.main.async {
                self.restartRequestedWithTiles = newTiles
            }
        }
    }
    
    // 재시작 타일 생성기
    private func generateRestartTiles() -> [GameTile] {
        var newTiles: [GameTile] = []
        let colors: [TileColor] = Array(repeating: .red, count: 8) + Array(repeating: .blue, count: 8)
        let shuffled = colors.shuffled()
        
        let tileSize: CGFloat = 80
        let minDistance: CGFloat = 100
        
        let minX: CGFloat = tileSize / 2 + 20
        let maxX: CGFloat = boardSize.width - (tileSize / 2) - 20
        let minY: CGFloat = tileSize / 2 + 70
        let maxY: CGFloat = boardSize.height - (tileSize / 2) - 20
        
        let center = CGPoint(x: boardSize.width / 2, y: boardSize.height / 2)
        
        for (index, color) in shuffled.enumerated() {
            if index == 0 {
                let randomRotation = Double.random(in: -45...45)
                newTiles.append(GameTile(color: color, boardX: center.x, boardY: center.y, rotationAngle: randomRotation))
                continue
            }
            
            var isPlaced = false
            var currentRadius: CGFloat = minDistance
            var globalAttemptCount = 0
            
            while !isPlaced && globalAttemptCount < 5000 {
                var foundSpot = false
                for _ in 0..<50 {
                    globalAttemptCount += 1
                    let angle = Double.random(in: 0...(2 * .pi))
                    let radius = CGFloat.random(in: minDistance...currentRadius)
                    
                    var randomX = center.x + radius * cos(angle)
                    var randomY = center.y + radius * sin(angle)
                    
                    randomX = max(minX, min(randomX, maxX))
                    randomY = max(minY, min(randomY, maxY))
                    
                    var isOverlapping = false
                    for existingTile in newTiles {
                        let dx = randomX - existingTile.boardX
                        let dy = randomY - existingTile.boardY
                        if sqrt(dx*dx + dy*dy) < minDistance {
                            isOverlapping = true
                            break
                        }
                    }
                    
                    if !isOverlapping {
                        newTiles.append(GameTile(color: color, boardX: randomX, boardY: randomY, rotationAngle: Double.random(in: -45...45)))
                        isPlaced = true
                        foundSpot = true
                        break
                    }
                }
                if !foundSpot { currentRadius += 10 }
            }
        }
        return newTiles
    }
}
