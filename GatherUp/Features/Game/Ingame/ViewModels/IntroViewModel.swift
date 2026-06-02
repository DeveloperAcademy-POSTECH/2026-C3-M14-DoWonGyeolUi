import SwiftUI
internal import Combine
import CoreGraphics

// 인트로 화면의 상태 및 타일 생성 로직을 관리하는 뷰 모델
class IntroViewModel: ObservableObject {
    
    // 인트로 진행 단계 상태 변수 (타이틀, 규칙, 카운트다운, 종료)
    @Published var currentPhase: IntroPhase = .title
    
    // 카운트다운 숫자 및 시작 문구를 표시하는 상태 변수
    @Published var countdownText: String = "3"
    
    // 게임에 사용될 타일의 초기 배치 데이터를 담는 배열
    @Published var generatedTiles: [GameTile] = []
    
    // 카운트다운 중 화면에 보여줄 회색 타일의 개수
    @Published var visibleTileCount: Int = 0
    
    // 타일 생성 타이머의 메모리 누수 방지 및 구독 제어용 변수
    private var tileCancellable: AnyCancellable?
    
    // 인트로 시퀀스 타이머 구동 시작 메서드
    func startSequence() {
        // 타이틀 표시 3초 후 규칙 설명 화면으로 전환
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation(.easeInOut(duration: 0.5)) {
                self.currentPhase = .rules
            }
        }
        
        // 규칙 설명 표시 후 총 9초 경과 시점 카운트다운 화면으로 전환
        DispatchQueue.main.asyncAfter(deadline: .now() + 9.0) {
            withAnimation(.easeInOut(duration: 0.5)) {
                self.currentPhase = .countdown
            }
            self.runCountdown()
        }
    }
    
    // 카운트다운 상태 변경 및 타일 등장 애니메이션 제어 메서드
    private func runCountdown() {
        // 카운트다운 1초 후 숫자 2로 변경
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { self.countdownText = "2" }
        }
        // 카운트다운 2초 후 숫자 1로 변경
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { self.countdownText = "1" }
        }
        // 카운트다운 3초 후 시작 텍스트 표시
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { self.countdownText = "시작!" }
        }
        // 시작 텍스트 1초 유지 후 인트로 시퀀스 종료 및 본 게임 진입
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            withAnimation(.easeInOut(duration: 0.5)) { self.currentPhase = .finished }
        }
        
        // 0.125초 간격으로 16개의 회색 타일 순차 등장 애니메이션 실행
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
    
    // 게임 재시작 시 카운트다운 단계로 상태를 되돌리고 시퀀스를 재구동하는 메서드
    func restartCountdown(in size: CGSize) {
        tileCancellable?.cancel()
        visibleTileCount = 0
        countdownText = "3"
        generateTiles(in: size)
        currentPhase = .countdown
        runCountdown()
    }
    
    // 본 게임에서 겹치지 않게 배치될 16개 타일의 레이아웃 좌표 사전 계산 메서드
    func generateTiles(in size: CGSize) {
        var newTiles: [GameTile] = []
        let colors: [TileColor] = Array(repeating: .red, count: 8) + Array(repeating: .blue, count: 8)
        let shuffledColors = colors.shuffled()
        
        let tileSize: CGFloat = 80
        let minDistance: CGFloat = 90
        
        // 가상 보드판 크기 고정 (800x400) 반영
        let boardWidth: CGFloat = 800
        let boardHeight: CGFloat = 400
        
        // 화면 가장자리 여백 지정
        let minX: CGFloat = tileSize / 2 + 20
        let maxX: CGFloat = boardWidth - (tileSize / 2) - 20
        let minY: CGFloat = tileSize / 2 + 70
        let maxY: CGFloat = boardHeight - (tileSize / 2) - 20
        
        // 거리 기반 타일 겹침 방지 알고리즘 수행
        for color in shuffledColors {
            var randomX: CGFloat = 0
            var randomY: CGFloat = 0
            var isOverlapping = true
            var attempts = 0
            
            // 좌표 중복 배치를 회피하기 위한 제한적 무한 루프 탐색
            while isOverlapping && attempts < 2000 {
                randomX = CGFloat.random(in: minX...maxX)
                randomY = CGFloat.random(in: minY...maxY)
                isOverlapping = false
                
                // 타일 중심간 거리를 유클리드 거리 공식으로 산출하여 최소 거리 침범 확인
                for existingTile in newTiles {
                    // 가상 보드판 기준의 절대 좌표를 그대로 사용하여 유클리드 거리 산출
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
            
            // 반복문이 닫히기 전에 배열에 추가
            // 파라미터를 boardX, boardY로 수정하고 나눗셈 연산 제거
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
