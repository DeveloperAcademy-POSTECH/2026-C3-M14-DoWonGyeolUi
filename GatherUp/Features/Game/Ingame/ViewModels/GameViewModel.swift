import SwiftUI
internal import Combine
import CoreGraphics
import GroupActivities

// 게임 전반 상태 및 비즈니스 로직 관리 뷰 모델
class GameViewModel: ObservableObject {
    
    @Published var tiles: [GameTile] = []
    @Published var timeRemaining: Double = 30.0
    let totalTime: Double = 30.0
    private var timerSubscription: AnyCancellable?
    private var cancellable = Set<AnyCancellable>()
    @Published var isGameOver: Bool = false
    
    // 공유된 재시작 타일 데이터 수신 상태 변수
    @Published var restartTiles: [GameTile]? = nil
    
    var finalRedScore: Int { tiles.filter { $0.color == .red }.count }
    var finalBlueScore: Int { tiles.filter { $0.color == .blue }.count }
    let boardSize = CGSize(width: 800, height: 400)
    
    init() {
        //타일 뒤집힘 이벤트 발생 시 원격으로 동기화하는 구독 생성.
        SharePlayManager.shared.$flippedTileID
            .receive(on: DispatchQueue.main)
            .sink { [weak self] id in
                guard let id else {return}
                self?.applyRemoteFlip(id)
            }
            .store(in: &cancellable)
        
        //현재 상태 변화가 있을 시 새 게임을 준비하도록 하는 구독 생성.
        SharePlayManager.shared.$currentStatus
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                guard let self else { return }
                guard status == .intro else { return }
                guard self.isGameOver else { return }
                guard let tiles = SharePlayManager.shared.initialTiles else { return }
                
                self.restartTiles = tiles
                self.isGameOver = false
                self.timeRemaining = 30.0
            }
            .store(in: &cancellable)
    }
    
    // 메모리 해제 및 백그라운드 작업 취소 처리
    deinit {
        timerSubscription?.cancel()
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
    func startGame(gameTiles: [GameTile]? = nil) {
        if let tiles = gameTiles, !tiles.isEmpty {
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
        let packet = GatherUpState(currentStatus: .playing, flippedTileID: id, redScore: 0, blueScore: 0, initialTiles: nil, lobbyState: nil)
        
        SharePlayManager.shared.send(packet)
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
        let restartTiles = makeInitialTiles()
        
        let packet = GatherUpState(
            currentStatus: .intro,
            flippedTileID: nil,
            redScore: 0,
            blueScore: 0,
            initialTiles: restartTiles,
            lobbyState: nil
        )
        SharePlayManager.shared.send(packet)
        
        DispatchQueue.main.async {
            self.restartTiles = restartTiles
        }
    }
}
