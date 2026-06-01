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
    
    // 0601 변경사항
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
    
    // 0601 원격 뒤집기 함수 추가
    private func applyRemoteFlip(_ id: UUID) {
        if let index = tiles.firstIndex(where: { $0.id == id }) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                tiles[index].color = tiles[index].color.toggled
            }
        }
    }
    
    // 게임 시작 및 타일 배치 로직을 수행하는 메서드
    func startGame(in size: CGSize, predefinedTiles: [GameTile]? = nil) {
        // 인트로 화면 등에서 미리 계산된 타일 배열이 전달된 경우 해당 데이터를 그대로 사용
        if let tiles = predefinedTiles, !tiles.isEmpty {
            self.tiles = tiles
            startTimer()
            return
        }
        
        // 새로 배치될 타일 배열 초기화
        var newTiles: [GameTile] = []
        // 빨간색 8개, 파란색 8개로 구성된 총 16개의 타일 색상 배열 생성
        let colors: [TileColor] = Array(repeating: .red, count: 8) + Array(repeating: .blue, count: 8)
        // 생성된 타일 색상 무작위 섞기
        let shuffledColors = colors.shuffled()
        
        // 개별 타일의 크기
        let tileSize: CGFloat = 80
        // 타일 간 겹침 방지를 위한 최소 유지 거리
        let minDistance: CGFloat = 90
        
        // 타일이 화면 밖이나 상단 UI를 침범하지 않도록 제한하는 여백 좌표 설정
        let minX: CGFloat = tileSize / 2 + 20
        let maxX: CGFloat = size.width - (tileSize / 2) - 20
        let minY: CGFloat = tileSize / 2 + 70
        let maxY: CGFloat = size.height - (tileSize / 2) - 20
        
        // 16개의 타일을 순회하며 겹치지 않는 위치 탐색
        for color in shuffledColors {
            var randomX: CGFloat = 0
            var randomY: CGFloat = 0
            var isOverlapping = true
            var attempts = 0
            
            // 겹치지 않는 좌표를 찾을 때까지 최대 2000번 반복 수행 (무한 루프 방지)
            while isOverlapping && attempts < 2000 {
                // 제한된 구역 내에서 무작위 X, Y 좌표 생성
                randomX = CGFloat.random(in: minX...maxX)
                randomY = CGFloat.random(in: minY...maxY)
                isOverlapping = false
                
                // 이미 배치된 타일들과의 거리 계산을 통해 겹침 여부 확인
                for existingTile in newTiles {
                    let dx = randomX - existingTile.xOffset
                    let dy = randomY - existingTile.yOffset
                    // 피타고라스 정리를 이용한 두 타일 중심점 간의 거리 계산
                    let distance = sqrt(dx*dx + dy*dy)
                    
                    // 계산된 거리가 최소 유지 거리보다 짧으면 겹친 것으로 판정
                    if distance < minDistance {
                        isOverlapping = true
                        break
                    }
                }
                attempts += 1
            }
            // 타일에 -45도에서 45도 사이의 무작위 회전 각도 부여
            let randomRotation = Double.random(in: -45...45)
            // 계산을 마친 타일 데이터를 배열에 추가
            newTiles.append(GameTile(color: color, xOffset: randomX, yOffset: randomY, rotationAngle: randomRotation))
        }
        // 완성된 타일 배열을 뷰 모델 상태에 반영
        self.tiles = newTiles
        // 타이머 시작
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
    
    // 0601 송신 함수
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
