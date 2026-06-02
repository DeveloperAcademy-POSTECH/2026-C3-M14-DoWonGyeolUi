import Foundation
import CoreGraphics

// 타일 색상 상태 정의 열거형
enum TileColor: String, CaseIterable, Codable {
    case red
    case blue
    
    // 반대 색상 반환 연산 프로퍼티
    var toggled: TileColor {
        self == .red ? .blue : .red
    }
}

// 단일 색판 타일 데이터 구조체
struct GameTile: Identifiable, Codable, Equatable {
    
    // SwiftUI 타일 식별용 고유 ID (SharePlay 기기 간 동기화 유지)
    let id: UUID
    
    // 현재 타일 색상
    var color: TileColor
    
    // 800x400 가상 보드판 기준 X 절대 좌표
    var boardX: CGFloat
    
    // 800x400 가상 보드판 기준 Y 절대 좌표
    var boardY: CGFloat
    
    // 타일 회전 각도 (Degrees)
    var rotationAngle: Double
    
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
