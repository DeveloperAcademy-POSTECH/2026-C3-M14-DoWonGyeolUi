import SwiftUI

struct SlantedShape: Shape {
    var splitRatio: CGFloat
    
    var animatableData: CGFloat {
        get { splitRatio }
        set { splitRatio = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let offset: CGFloat = 40
        path.move(to: CGPoint(x: rect.width * splitRatio + offset, y: 0))
        path.addLine(to: CGPoint(x: rect.width * splitRatio - offset, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: 0))
        return path
    }
}

struct ScoreView: View {
    @StateObject var viewModel: ScoreViewModel
    
    // 분기 처리용 동작 클로저
    var onRestartGame: () -> Void
    var onExitToLobby: () -> Void
    
    var splitRatio: CGFloat {
        if !viewModel.isRevealed { return 0.5 }
        if viewModel.redScore > viewModel.blueScore { return 0.65 }
        if viewModel.blueScore > viewModel.redScore { return 0.35 }
        return 0.5
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.blueTile.ignoresSafeArea()
                
                SlantedShape(splitRatio: splitRatio)
                    .fill(Color.redTile)
                    .ignoresSafeArea()
                
                ZStack {
                    if viewModel.redScore < viewModel.blueScore {
                        SlantedShape(splitRatio: splitRatio)
                            .fill(Color.black)
                    } else if viewModel.blueScore < viewModel.redScore {
                        Color.black
                            .mask(
                                Rectangle()
                                    .fill(style: FillStyle(eoFill: true))
                                    .overlay(SlantedShape(splitRatio: splitRatio).blendMode(.destinationOut))
                            )
                    }
                }
                .ignoresSafeArea()
                .opacity(viewModel.isRevealed && (viewModel.redScore != viewModel.blueScore) ? 0.3 : 0.0)
                
                Text("VS")
                    .font(.system(size: 70, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 5)
                    .position(x: geo.size.width * splitRatio, y: geo.size.height / 2)
                    .zIndex(10)
                
                TeamScoreView(
                    teamName: "홍팀",
                    score: viewModel.redScore,
                    isSpinning: $viewModel.isSpinning,
                    isRevealed: viewModel.isRevealed,
                    isWinner: viewModel.redScore > viewModel.blueScore,
                    isTie: viewModel.redScore == viewModel.blueScore
                )
                .position(x: geo.size.width * (splitRatio / 2), y: geo.size.height / 2)
                
                TeamScoreView(
                    teamName: "청팀",
                    score: viewModel.blueScore,
                    isSpinning: $viewModel.isSpinning,
                    isRevealed: viewModel.isRevealed,
                    isWinner: viewModel.blueScore > viewModel.redScore,
                    isTie: viewModel.redScore == viewModel.blueScore
                )
                .position(x: geo.size.width * splitRatio + geo.size.width * (1 - splitRatio) / 2, y: geo.size.height / 2)
                
                if viewModel.isRevealed {
                    HStack(spacing: 16) {
                        Button(action: { onExitToLobby() }) {
                            Text("대기실")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.timerText)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                                .background(Color.bgAsset)
                                .cornerRadius(12)
                        }
                        
                        Button(action: { onRestartGame() }) {
                            Text("↻ 다시하기")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                                .background(Color.timerText)
                                .cornerRadius(12)
                        }
                    }
                    .position(x: geo.size.width - 160, y: geo.size.height - 50)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    
                    Button(action: { onExitToLobby() }) {
                        ZStack {
                            Circle()
                                .fill(Color.timerBg)
                                .frame(width: 36, height: 36)
                            
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.timerText)
                        }
                    }
                    .position(x: geo.size.width - 40, y: 40)
                    .transition(.opacity)
                }
            }
        }
    }
}

struct TeamScoreView: View {
    let teamName: String
    let score: Int
    @Binding var isSpinning: Bool
    let isRevealed: Bool
    let isWinner: Bool
    let isTie: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            if isRevealed && isWinner {
                Text("승리!")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .timerText, radius: 1, x: 2, y: 2)
                    .shadow(color: .timerText, radius: 1, x: -2, y: 2)
                    .shadow(color: .timerText, radius: 1, x: 2, y: -2)
                    .shadow(color: .timerText, radius: 1, x: -2, y: -2)
                    .transition(.scale(scale: 0.1).combined(with: .opacity))
                    .offset(y: -10)
            } else if isRevealed && isTie {
                Text("무승부")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .transition(.scale(scale: 0.1).combined(with: .opacity))
            } else {
                Text("승리!")
                    .font(.system(size: 40, weight: .black))
                    .opacity(0)
            }
            
            Text(teamName)
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(.white)
            
            HStack(spacing: 10) {
                RouletteDigit(targetDigit: (score / 100) % 10, isSpinning: $isSpinning)
                RouletteDigit(targetDigit: (score / 10) % 10, isSpinning: $isSpinning)
                RouletteDigit(targetDigit: score % 10, isSpinning: $isSpinning)
            }
        }
        .opacity(isRevealed && !isWinner && !isTie ? 0.6 : 1.0)
        .scaleEffect(isRevealed && !isWinner && !isTie ? 0.9 : 1.0)
    }
}
