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

//타일 생성 전역 함수
func makeInitialTiles() -> [GameTile] {
    var InitialTiles: [GameTile] = []
    let colors: [TileColor] = Array(repeating: .red, count: 8) + Array(repeating: .blue, count: 8)
    let shuffled = colors.shuffled()
    let boardSize = CGSize(width: 800, height: 400)
    
    let tileSize: CGFloat = 80
    let minDistance: CGFloat = 100
    
    let minX: CGFloat = tileSize / 2 + 20
    let maxX: CGFloat = boardSize.width - (tileSize / 2) - 20
    let minY: CGFloat = tileSize / 2 + 70
    let maxY: CGFloat = boardSize.height - (tileSize / 2) - 20
    
    let center = CGPoint(x: boardSize.width / 2, y: boardSize.height / 2)
    
    for (index, color) in shuffled.enumerated() {
        if index == 0 {
            let randomRotation = Double.random(in: -45...45)
            InitialTiles.append(GameTile(color: color, boardX: center.x, boardY: center.y, rotationAngle: randomRotation))
            continue
        }
        
        var isPlaced = false
        var currentRadius: CGFloat = minDistance
        var globalAttemptCount = 0
        
        while !isPlaced && globalAttemptCount < 5000 {
            var foundSpot = false
            for _ in 0..<50 {
                globalAttemptCount += 1
                let angle = Double.random(in: 0...(2 * .pi))
                let radius = CGFloat.random(in: minDistance...currentRadius)
                
                var randomX = center.x + radius * cos(angle)
                var randomY = center.y + radius * sin(angle)
                
                randomX = max(minX, min(randomX, maxX))
                randomY = max(minY, min(randomY, maxY))
                
                var isOverlapping = false
                for existingTile in InitialTiles {
                    let dx = randomX - existingTile.boardX
                    let dy = randomY - existingTile.boardY
                    if sqrt(dx*dx + dy*dy) < minDistance {
                        isOverlapping = true
                        break
                    }
                }
                
                if !isOverlapping {
                    InitialTiles.append(GameTile(color: color, boardX: randomX, boardY: randomY, rotationAngle: Double.random(in: -45...45)))
                    isPlaced = true
                    foundSpot = true
                    break
                }
            }
            if !foundSpot { currentRadius += 10 }
        }
    }
    return InitialTiles
}
