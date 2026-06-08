import SwiftUI
import Combine
import CoreGraphics

// 인트로 화면 상태 및 타일 생성 로직 관리 뷰 모델
class IntroViewModel: ObservableObject {
    
    @Published var currentPhase: IntroPhase = .title
    @Published var countdownText: String = "3"
    @Published var gameTiles: [GameTile] = []
    @Published var visibleTileCount: Int = 0
    private var tileCancellable: AnyCancellable?
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        SharePlayManager.shared.$initialTiles
            .receive(on: DispatchQueue.main)
            .sink { [weak self] tiles in
                guard let tiles else {return}
                self?.gameTiles = tiles
            }
            .store(in: &cancellables)
    }
    // 인트로 시퀀스 시작
    func startSequence() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { // TODO: 3.0으로 다시 변경
            withAnimation(.easeInOut(duration: 0.5)) {
                self.currentPhase = .rules
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { // TODO: 9.0으로 다시 변경
            withAnimation(.easeInOut(duration: 0.5)) {
                self.currentPhase = .countdown
            }
            self.runCountdown()
        }
    }
    
    // 카운트다운 텍스트 갱신 및 타일 등장 애니메이션 실행
    private func runCountdown() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { self.countdownText = "2" }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { self.countdownText = "1" }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { self.countdownText = "시작!" }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            withAnimation(.easeInOut(duration: 0.5)) { self.currentPhase = .finished }
        }
        
        tileCancellable = Timer.publish(every: 0.03, on: .main, in: .common) // TODO: 0.125로 다시 변경
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.visibleTileCount < 16 {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        self.visibleTileCount += 1
                    }
                } else {
                    self.tileCancellable?.cancel()
                }
            }
    }
    
    // 카운트다운 상태 초기화 및 재시작 (공유 타일 데이터의 고유 식별자 보존을 위한 자체 생성 로직 제외)
    func restartCountdown() {
        
        SoundManager.instance.pauseSound()
        tileCancellable?.cancel()
        visibleTileCount = 0
        countdownText = "3"
        currentPhase = .countdown
        runCountdown()
    }
    
    // 가상 보드판 기준 초기 타일 좌표 계산 및 생성
    func generateTiles(isHost: Bool) {
        
        guard isHost else {return}
        
        let tiles =  makeInitialTiles()
        gameTiles = tiles
        
        let packet = GatherUpState(
            currentStatus: .intro,
            flippedTileID: nil,
            redScore: 0,
            blueScore: 0,
            initialTiles: tiles,
            lobbyState: nil
        )
        SharePlayManager.shared.send(packet)
        
    }
    
}
