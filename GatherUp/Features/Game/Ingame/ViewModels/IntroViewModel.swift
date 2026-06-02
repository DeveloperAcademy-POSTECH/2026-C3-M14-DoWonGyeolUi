import SwiftUI
internal import Combine
import CoreGraphics

// 인트로 화면 상태 및 타일 생성 로직 관리 뷰 모델
class IntroViewModel: ObservableObject {
    
    @Published var currentPhase: IntroPhase = .title
    @Published var countdownText: String = "3"
    @Published var generatedTiles: [GameTile] = []
    @Published var visibleTileCount: Int = 0
    private var tileCancellable: AnyCancellable?
    
    // 인트로 시퀀스 시작
    func startSequence() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation(.easeInOut(duration: 0.5)) {
                self.currentPhase = .rules
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 9.0) {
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
        
        tileCancellable = Timer.publish(every: 0.125, on: .main, in: .common)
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
        tileCancellable?.cancel()
        visibleTileCount = 0
        countdownText = "3"
        currentPhase = .countdown
        runCountdown()
    }
    
    // 가상 보드판 기준 초기 타일 좌표 계산 및 생성
    func generateTiles() {
        var newTiles: [GameTile] = []
        let colors: [TileColor] = Array(repeating: .red, count: 8) + Array(repeating: .blue, count: 8)
        let shuffledColors = colors.shuffled()
        
        let tileSize: CGFloat = 80
        let minDistance: CGFloat = 90
        
        let boardWidth: CGFloat = 800
        let boardHeight: CGFloat = 400
        
        let minX: CGFloat = tileSize / 2 + 20
        let maxX: CGFloat = boardWidth - (tileSize / 2) - 20
        let minY: CGFloat = tileSize / 2 + 70
        let maxY: CGFloat = boardHeight - (tileSize / 2) - 20
        
        for color in shuffledColors {
            var randomX: CGFloat = 0
            var randomY: CGFloat = 0
            var isOverlapping = true
            var attempts = 0
            
            while isOverlapping && attempts < 2000 {
                randomX = CGFloat.random(in: minX...maxX)
                randomY = CGFloat.random(in: minY...maxY)
                isOverlapping = false
                
                for existingTile in newTiles {
                    let dx = randomX - existingTile.boardX
                    let dy = randomY - existingTile.boardY
                    let distance = sqrt(dx*dx + dy*dy)

                    if distance < minDistance {
                        isOverlapping = true
                        break
                    }
                }
                attempts += 1
            }
            
            let randomRotation = Double.random(in: -45...45)
            
            newTiles.append(
                GameTile(
                    color: color,
                    boardX: randomX,
                    boardY: randomY,
                    rotationAngle: randomRotation
                )
            )
        }
        
        self.generatedTiles = newTiles
    }
}
