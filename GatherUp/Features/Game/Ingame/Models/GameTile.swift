import Foundation
import CoreGraphics

// 1. 타일의 색상 상태를 정의하는 열거형
enum TileColor: String, CaseIterable, Codable {
    case red
    case blue
    
    var toggled: TileColor {
        self == .red ? .blue : .red
    }
}

// 2. 하나의 색판 타일에 대한 데이터를 담는 구조체
struct GameTile: Identifiable, Codable {
    
    // SwiftUI에서 각 타일을 구별하기 위한 고유 ID
    // SharePlay를 통해 다른 기기로 전송될 때도 동일한 ID가 유지되어야 함
    let id: UUID
    
    // 현재 타일의 색상 (red 또는 blue)
    var color: TileColor
    
    // 하이파이 모델의 '불규칙한 배치'를 위한 속성들
    // 기기 해상도와 무관하게 800x400 가상 보드판 기준의 절대 좌표 사용
    var boardX: CGFloat
    var boardY: CGFloat
    var rotationAngle: Double // 타일의 무작위 회전 각도 (Degrees)
    
    init(
        id: UUID = UUID(),
        color: TileColor,
        boardX: CGFloat,
        boardY: CGFloat,
        rotationAngle: Double
    ) {
        self.id = id
        self.color = color
        self.boardX = boardX
        self.boardY = boardY
        self.rotationAngle = rotationAngle
    }
}
