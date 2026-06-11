import SwiftUI

extension Color {
    static let bgAsset = Color(hex: "F3EBCA")
    static let timerBg = Color(hex: "FCFAF3")
    static let timerText = Color(hex: "F76E0B")
    static let redTile = Color(hex: "E34242")
    static let blueTile = Color(hex: "4272E3")
    static let progressBg = Color(hex: "D9D9D9")
    static let progressTop = Color(hex: "FF8D28")
    static let progressBottom = Color(hex: "F76E0B")
    
    init(hex: String) {
        let scanner = Scanner(string: hex)
        _ = scanner.scanString("#")
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255.0
        let g = Double((rgb >>  8) & 0xFF) / 255.0
        let b = Double((rgb >>  0) & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

// 우측 끝부분만 둥글게 마감하는 커스텀 도형
struct RightRoundedRectangle: Shape {
    var radius: CGFloat
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: max(0, rect.width - radius), y: 0))
        path.addArc(
            center: CGPoint(x: max(0, rect.width - radius), y: radius),
            radius: radius,
            startAngle: Angle(degrees: -90),
            endAngle: Angle(degrees: 0),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.width, y: max(radius, rect.height - radius)))
        path.addArc(
            center: CGPoint(x: max(0, rect.width - radius), y: max(radius, rect.height - radius)),
            radius: radius,
            startAngle: Angle(degrees: 0),
            endAngle: Angle(degrees: 90),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        return path
    }
}

// 타이머용 빗살 무늬(스트라이프) 패턴을 그리는 커스텀 뷰
struct StripePattern: View {
    var primaryColor: Color
    var secondaryColor: Color
    
    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(secondaryColor))
            
            let stripeWidth: CGFloat = 16
            let spacing: CGFloat = 16
            
            var path = Path()
            let offset = size.height * 0.5
            
            for x in stride(from: -size.height, to: size.width + size.height, by: stripeWidth + spacing) {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x + stripeWidth, y: 0))
                path.addLine(to: CGPoint(x: x + stripeWidth - offset, y: size.height))
                path.addLine(to: CGPoint(x: x - offset, y: size.height))
                path.closeSubpath()
            }
            context.fill(path, with: .color(primaryColor))
        }
    }
}

struct GameView: View {
    @StateObject private var viewModel = GameViewModel()
    @State private var isBlinking = false
    @State private var showScoreView = false
    
    var onExitToLobby: () -> Void
    var onExitToMain: () -> Void
    var gameTiles: [GameTile] = []
    var onRestartToIntro: ([GameTile]) -> Void = { _ in }
    
    var body: some View {
        GeometryReader { geo in
            let scaleRatio = min(
                geo.size.width / viewModel.boardSize.width,
                geo.size.height / viewModel.boardSize.height
            )
            
            ZStack(alignment: .top) {
                Color.bgAsset.ignoresSafeArea()
                tileBoard(geo: geo, scaleRatio: scaleRatio)
                topTimerBar(geo: geo)
                warningBorder()
                gameOverOverlay(geo: geo)
                if viewModel.isSpectatorInteractionBlockedToastPresented {
                                VStack {
                                    Spacer()
                
                                    SpectatorToastView()
                                        .padding(.bottom, 36)  //이거는 상황봐서 빼도 될 것 같아요
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .transition(.opacity)
                                .zIndex(10)
                      }
                
                scoreViewOverlay()
            }
            .animation(.easeInOut(duration: 0.2), value: viewModel.isSpectatorInteractionBlockedToastPresented)
            .onChange(of: viewModel.restartTiles) { _, restartTiles in
                if let tiles = restartTiles {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        showScoreView = false
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        onRestartToIntro(tiles)
                    }
                }
            }
            .onChange(of: geo.size) { _, newSize in
                if newSize.width > newSize.height && viewModel.tiles.isEmpty {
                    viewModel.startGame(gameTiles: gameTiles)
                }
            }
            // 10초 경고 테두리 깜빡임 연동
            .onChange(of: viewModel.timeRemaining) { _, time in
                if time <= 10.0 && time > 0 {
                    if !isBlinking {
                        withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                            isBlinking = true
                        }
                    }
                } else if time <= 0 {
                    isBlinking = false
                }
            }
            .onChange(of: viewModel.isGameOver) { _, isOver in
                if isOver {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            showScoreView = true
                        }
                    }
                }
            }
            .onAppear {
                SoundManager.instance.playSound(
                    name: "GameBGM",
                    ext: "mp3",
                    loop: true
                )
                
                if geo.size.width > geo.size.height && viewModel.tiles.isEmpty {
                    viewModel.startGame(gameTiles: gameTiles)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
    }
    
    // 남은 시간 비율에 따라 주황색 -> 빨간색으로 변환하는 동적 색상 함수 (전경색)
    private func getDynamicPrimaryColor(ratio: Double) -> Color {
        let pR = 1.0
        let pG = 0.36 + (0.55 - 0.36) * ratio // Start(Orange): 0.55, End(Red): 0.36
        let pB = 0.36 + (0.16 - 0.36) * ratio // Start(Orange): 0.16, End(Red): 0.36
        return Color(red: pR, green: pG, blue: pB)
    }
    
    // 남은 시간 비율에 따라 주황색 -> 빨간색으로 변환하는 동적 색상 함수 (배경색)
    private func getDynamicSecondaryColor(ratio: Double) -> Color {
        let sR = 0.89 + (0.97 - 0.89) * ratio // Start(Orange): 0.97, End(Red): 0.89
        let sG = 0.26 + (0.43 - 0.26) * ratio // Start(Orange): 0.43, End(Red): 0.26
        let sB = 0.26 + (0.04 - 0.26) * ratio // Start(Orange): 0.04, End(Red): 0.26
        return Color(red: sR, green: sG, blue: sB)
    }
    
    @ViewBuilder
    private func tileBoard(geo: GeometryProxy, scaleRatio: CGFloat) -> some View {
        ZStack {
            ForEach(viewModel.tiles) { tile in
                RoundedRectangle(cornerRadius: 16)
                    .fill(tile.color == .red ? Color.redTile : Color.blueTile)
                    .frame(width: 80, height: 80)
                    .rotation3DEffect(
                        .degrees(tile.color == .red ? 0 : 180),
                        axis: (x: 0.0, y: 1.0, z: 0.0)
                    )
                    .rotationEffect(.degrees(tile.rotationAngle))
                    .position(x: tile.boardX, y: tile.boardY)
                    .onTapGesture {
                        guard viewModel.isPlayer else {
                            viewModel.showSpectatorInteractionBlockedToast()
                            return
                        }
                        
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            viewModel.flipTile(id: tile.id)
                        }
                    }
            }
        }
        .frame(width: viewModel.boardSize.width, height: viewModel.boardSize.height)
        .scaleEffect(scaleRatio)
        .position(x: geo.size.width / 2, y: geo.size.height / 2)
    }
    
    @ViewBuilder
    private func topTimerBar(geo: GeometryProxy) -> some View {
        // 타이머 길이와 색상을 모두 제어하는 전체 진행도 비율 (30초 -> 0초)
        let ratio = max(0, viewModel.timeRemaining / viewModel.totalTime)
        
        let primaryColor = getDynamicPrimaryColor(ratio: ratio)
        let secondaryColor = getDynamicSecondaryColor(ratio: ratio)
        
        // 빈 트랙(배경)용 단일 색상
        let trackColor = Color.black.opacity(0.1)
        
        GeometryReader { barGeo in
            ZStack(alignment: .leading) {
                // 1. 지나간 자리에 남는 전체 너비 배경 트랙
                Rectangle()
                    .fill(trackColor)
                    .frame(width: barGeo.size.width)
                
                // 2. 시간이 줄어드는 실제 타이머
                StripePattern(primaryColor: primaryColor, secondaryColor: secondaryColor)
                    .frame(width: barGeo.size.width * CGFloat(ratio))
                    .animation(.linear(duration: 0.1), value: viewModel.timeRemaining)
                // 우측 끝부분만 둥글게 자르기
                    .clipShape(RightRoundedRectangle(radius: 9))
            }
        }
        .frame(height: 18)
        .frame(maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
    }
    
    @ViewBuilder
    private func warningBorder() -> some View {
        if viewModel.timeRemaining <= 10.0 && viewModel.timeRemaining > 0 {
            // 경고 테두리도 전체 비율과 연동하여 타이머와 동일한 색상 적용
            let ratio = max(0, viewModel.timeRemaining / viewModel.totalTime)
            let dynamicColor = getDynamicPrimaryColor(ratio: ratio)
            
            RoundedRectangle(cornerRadius: 58, style: .continuous)
                .stroke(dynamicColor, lineWidth: 16)
                .blur(radius: 8)
                .clipShape(RoundedRectangle(cornerRadius: 58, style: .continuous))
                .ignoresSafeArea()
                .opacity(isBlinking ? 1.0 : 0.5)
        }
    }
    
    @ViewBuilder
    private func gameOverOverlay(geo: GeometryProxy) -> some View {
        if viewModel.isGameOver {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            Text("게임 종료!")
                .font(.system(size: 80, weight: .black))
                .foregroundColor(.white)
                .shadow(color: .progressBottom, radius: 2, x:  3, y:  0)
                .shadow(color: .progressBottom, radius: 2, x: -3, y:  0)
                .shadow(color: .progressBottom, radius: 2, x:  0, y:  3)
                .shadow(color: .progressBottom, radius: 2, x:  0, y: -3)
                .shadow(color: .progressBottom, radius: 2, x:  2, y:  2)
                .shadow(color: .progressBottom, radius: 2, x: -2, y: -2)
                .shadow(color: .progressBottom, radius: 2, x:  2, y: -2)
                .shadow(color: .progressBottom, radius: 2, x: -2, y:  2)
                .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 10)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
                .transition(.scale(scale: 0.5).combined(with: .opacity))
        }
    }
    
    @ViewBuilder
    private func scoreViewOverlay() -> some View {
        if showScoreView {
            ScoreView(
                viewModel: ScoreViewModel(red: viewModel.finalRedScore, blue: viewModel.finalBlueScore),
                onRestartGame: {
                    viewModel.sendRestartMessage()
                },
                onExitToLobby: {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        showScoreView = false
                        onExitToLobby()
                    }
                    viewModel.sendExitToLobbyMessage()
                },
                onExitToMain: {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        showScoreView = false
                        onExitToMain()
                    }
                    
                    
                }
            )
            // 상단으로 날아가는 transition을 삭제하고 부드러운 페이드 효과만 남김
            .transition(.opacity)
            .zIndex(100)
        }
    }
}

#Preview(traits: .landscapeLeft) {
    GameView(onExitToLobby: {}, onExitToMain: {})
}
