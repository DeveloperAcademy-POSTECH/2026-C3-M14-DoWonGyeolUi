import Foundation
import CoreGraphics

// 인트로 진행 단계를 나타내는 열거형
enum IntroPhase {
    case title      // 1. 게임 이름 등장 (3초)
    case rules      // 2. 규칙 설명 (6초)
    case countdown  // 3. 카운트다운 및 회색 타일 (3초)
    case finished   // 4. 게임 화면으로 전환
}

// 배경에 깔릴 회색 타일 모델
struct GrayTile: Identifiable {
    let id = UUID()
    let xOffset: CGFloat
    let yOffset: CGFloat
    let rotationAngle: Double
}
