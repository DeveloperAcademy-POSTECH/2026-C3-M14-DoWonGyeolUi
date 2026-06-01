import Foundation
import CoreGraphics

// 1. 타일의 색상 상태를 정의하는 열거형
enum TileColor: CaseIterable {
    case red
    case blue
    
    // 타일을 터치했을 때 색상을 반대로 뒤집기 위한 유틸리티 변수
    var toggled: TileColor {
        self == .red ? .blue : .red
    }
}

// 2. 하나의 색판 타일에 대한 데이터를 담는 구조체
struct GameTile: Identifiable {
    let id = UUID()          // SwiftUI에서 각 타일을 구별하기 위한 고유 ID
    var color: TileColor     // 현재 타일의 색상 (red 또는 blue)
    
    // 하이파이 모델의 '불규칙한 배치'를 위한 속성들
    var xOffset: CGFloat     // 화면 중심 기준 X축 무작위 위치
    var yOffset: CGFloat     // 화면 중심 기준 Y축 무작위 위치
    var rotationAngle: Double // 타일의 무작위 회전 각도 (Degrees)
}
