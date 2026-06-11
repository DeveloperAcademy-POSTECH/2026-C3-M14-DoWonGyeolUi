import SwiftUI
import Combine
import CoreGraphics
import GroupActivities

// 게임 상태 및 비즈니스 로직 관리 뷰 모델
class GameViewModel: ObservableObject {
    
    var isPlayer: Bool {
        
        let manager = SharePlayManager.shared
        
        guard let session = manager.currentSession else {return false}
        
        let myID = session.localParticipant.id
        
        return manager.lobbyState.slots.contains { slot in
            slot.player?.id == myID
        }
    }
    @Published var isSpectatorInteractionBlockedToastPresented = false
    private var spectatorToastTask: Task< Void, Never >?
    
    @Published var tiles: [GameTile] = []
    @Published var timeRemaining: Double = 3.0 // TODO: 다시 30초로 변경해야함
    let totalTime: Double = 3.0 // TODO: 다시 30초로 변경해야함
    private var timerSubscription: AnyCancellable?
    private var cancellable = Set<AnyCancellable>()
    @Published var isGameOver: Bool = false
    
    // 재시작 타일 데이터 수신 상태
    @Published var restartTiles: [GameTile]? = nil
    
    var finalRedScore: Int { tiles.filter { $0.color == .red }.count }
    var finalBlueScore: Int { tiles.filter { $0.color == .blue }.count }
    let boardSize = CGSize(width: 800, height: 400)
    
    // 다중 터치 방지용 기준 시간
    private var lastTapTime: Date = .distantPast
    
    init() {
        // 타일 상태 원격 동기화 구독
        SharePlayManager.shared.$flippedTileID
            .receive(on: DispatchQueue.main)
            .sink { [weak self] id in
                guard let id else {return}
                self?.applyRemoteFlip(id)
            }
            .store(in: &cancellable)
        
        // 상태 변화 감지 및 게임 초기화 구독
        SharePlayManager.shared.$currentStatus
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                guard let self else { return }
                guard status == .intro else { return }
                
                // 초기 동기화 오류 방지용 게임 오버 상태 검증
                guard self.isGameOver else { return }
                
                guard let tiles = SharePlayManager.shared.initialTiles else { return }
                
                self.restartTiles = tiles
                self.isGameOver = false
                self.timeRemaining = 3.0 // TODO: 다시 30초로 변경해야함
            }
            .store(in: &cancellable)
    }
    
    // 메모리 해제 및 타이머 작업 취소
    deinit {
        timerSubscription?.cancel()
    }
    
    // 원격 타일 반전 상태 적용
    private func applyRemoteFlip(_ id: UUID) {
        if let index = tiles.firstIndex(where: { $0.id == id }) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                tiles[index].color = tiles[index].color.toggled
            }
        }
    }
    
    // 게임 데이터 설정 및 시작
    func startGame(gameTiles: [GameTile]? = nil) {
        if let tiles = gameTiles, !tiles.isEmpty {
            self.tiles = tiles
        } else {
            self.tiles = []
        }
        startTimer()
    }
    
    // 게임 타이머 구동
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
    
    // 타일 반전 이벤트 패킷 전송
    private func sendFlipEvent(_ id: UUID) {
        
        let packet = GatherUpState(
            currentStatus: .playing,
            flippedTileID: id,
            redScore: 0,
            blueScore: 0,
            initialTiles: nil,
            lobbyState: nil,
        )
        
        SharePlayManager.shared.send(packet)
    }
    
    
    // 로컬 터치 이벤트 처리 및 공유
    func flipTile(id: UUID) {
        
        guard isPlayer else {return}
        
        let now = Date()
        
        // 다중 터치 방지 간격 검증 (0.05초)
        guard now.timeIntervalSince(lastTapTime) > 0.05 else { return }
        lastTapTime = now
        
        guard timeRemaining > 0 else { return }
        
        if let index = tiles.firstIndex(where: { $0.id == id }) {
            tiles[index].color = tiles[index].color.toggled
        }
        sendFlipEvent(id)
    }
    
    func showSpectatorInteractionBlockedToast() {
        
        spectatorToastTask?.cancel()
        isSpectatorInteractionBlockedToastPresented = true
        
        spectatorToastTask = Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000 )
            
            guard !Task.isCancelled else { return }
            
            DispatchQueue.main.async {
                self.isSpectatorInteractionBlockedToastPresented = false
            }
            
        }
    }
    
    // 재시작 패킷 전송 및 화면 상태 업데이트
    func sendRestartMessage() {
        let restartTiles = makeInitialTiles()
        
        let packet = GatherUpState(
            currentStatus: .intro,
            flippedTileID: nil,
            redScore: 0,
            blueScore: 0,
            initialTiles: restartTiles,
            lobbyState: nil,
        )
        SharePlayManager.shared.send(packet)
        
        DispatchQueue.main.async {
            self.restartTiles = restartTiles
        }
    }
    func sendExitToLobbyMessage() {
        
        let packet = GatherUpState(
            currentStatus: .lobby,
            flippedTileID: nil,
            redScore: 0,
            blueScore: 0,
            initialTiles: nil,
            lobbyState: SharePlayManager.shared.lobbyState
        )
        SharePlayManager.shared.send(packet)
    }
    
}

