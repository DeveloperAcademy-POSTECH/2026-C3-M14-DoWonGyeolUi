import SwiftUI
internal import Combine
import CoreGraphics
import GroupActivities

// 게임의 전반적인 상태와 비즈니스 로직을 관리하는 뷰 모델
class GameViewModel: ObservableObject {
    
    // 그룹 세션 메신저 추가
    private var messenger: GroupSessionMessenger?
    
    // 받은 테스트 변수 추가
    private var receiveTask: Task<Void, Never>?
    
    // 화면에 렌더링될 타일 배열
    @Published var tiles: [GameTile] = []
    // 게임 남은 시간
    @Published var timeRemaining: Double = 30.0
    // 게임 전체 시간 상수
    let totalTime: Double = 30.0
    // 타이머 메모리 누수 방지 및 구독 관리를 위한 변수
    private var timerSubscription: AnyCancellable?
    // 게임 종료 여부 상태
    @Published var isGameOver: Bool = false
    
    // 홍팀(빨간색) 타일의 최종 개수 계산
    var finalRedScore: Int { tiles.filter { $0.color == .red }.count }
    // 청팀(파란색) 타일의 최종 개수 계산
    var finalBlueScore: Int { tiles.filter { $0.color == .blue }.count }
    
    // 모든 기기가 동일하게 공유할 가상의 보드판 크기 고정 (800x400)
    let boardSize = CGSize(width: 800, height: 400)
    
    init() {
        if let session = SharePlayManager.shared.currentSession {
            setupMessenger(session)
        }
    }
    
    // 메신저 셋업
    private func setupMessenger(
        _ session: GroupSession<GatherUpActivity>
    ) {
        messenger = GroupSessionMessenger(session: session)
        receiveTask = Task {
            guard let messenger else { return }
            for await (message, _) in messenger.messages(of: GatherUpState.self) {
                guard let tileID = message.flippedTileID else { continue }
                applyRemoteFlip(tileID)
            }
        }
    }
    
    // 원격 뒤집기 함수
    private func applyRemoteFlip(_ id: UUID) {
        if let index = tiles.firstIndex(where: { $0.id == id }) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                tiles[index].color = tiles[index].color.toggled
            }
        }
    }
    
    // 게임 시작 로직 (타일 중복 생성 제거, 수신 데이터 그대로 적용)
    func startGame(predefinedTiles: [GameTile]? = nil) {
        // 로비에서 SharePlay를 통해 넘어온 원본 데이터를 그대로 렌더링 배열에 주입
        if let tiles = predefinedTiles, !tiles.isEmpty {
            self.tiles = tiles
        } else {
            // 프리뷰 환경이나 데이터 수신 실패 시 작동할 안전 장치 (비어있는 상태로 게임이 터지지 않게 보호)
            self.tiles = []
        }
        
        // 데이터 세팅 완료 후 타이머 구동
        startTimer()
    }
    
    // 타이머를 생성하고 남은 시간을 차감하는 메서드
    private func startTimer() {
        // 남은 시간을 초기화하고 게임 종료 상태 해제
        timeRemaining = totalTime
        isGameOver = false
        // 기존에 실행 중인 타이머가 있다면 중복 실행되지 않도록 취소
        timerSubscription?.cancel()
        
        // 0.1초마다 메인 스레드에서 이벤트를 발생시키는 타이머 설정
        timerSubscription = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                // 남은 시간이 0보다 크면 0.1초씩 차감
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 0.1
                } else {
                    // 시간이 모두 소진된 경우 남은 시간을 0으로 고정하고 타이머 종료
                    self.timeRemaining = 0
                    self.timerSubscription?.cancel()
                    // 부드러운 애니메이션과 함께 게임 종료 상태로 전환
                    withAnimation(.easeOut(duration: 0.5)) {
                        self.isGameOver = true
                    }
                }
            }
    }
    
    // 송신 함수
    private func sendFlipEvent(_ id: UUID) {
        guard let messenger else { return }
        
        let packet = GatherUpState(
            currentStatus: .playing,
            flippedTileID: id,
            redScore: 0,
            blueScore: 0,
            initialTiles: nil
        )
        
        Task {
            try? await messenger.send(packet)
        }
    }
    
    // 특정 타일을 터치했을 때 색상을 뒤집는 메서드
    func flipTile(id: UUID) {
        guard timeRemaining > 0 else { return }
        
        if let index = tiles.firstIndex(where: { $0.id == id }) {
            tiles[index].color = tiles[index].color.toggled
        }
        sendFlipEvent(id)
    }
}
