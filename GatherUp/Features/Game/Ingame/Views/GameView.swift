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

struct GameView: View {
    @StateObject private var viewModel = GameViewModel()
    @State private var isBlinking = false
    @State private var showScoreView = false
    
    var predefinedTiles: [GameTile] = []
    
    // 공유받은 신규 타일 배열의 상위 뷰 전달용 클로저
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
                scoreViewOverlay()
            }
            // 재시작 패킷 수신 감지 및 동기화 처리
            .onChange(of: viewModel.restartRequestedWithTiles) { _, sharedNewTiles in
                if let tiles = sharedNewTiles {
                    // 스코어 화면 종료 처리
                    withAnimation(.easeInOut(duration: 0.5)) {
                        showScoreView = false
                    }
                    // 인트로 화면 전환 및 원본 타일 데이터 전달
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        onRestartToIntro(tiles)
                    }
                }
            }
            .onChange(of: geo.size) { _, newSize in
                if newSize.width > newSize.height && viewModel.tiles.isEmpty {
                    viewModel.startGame(predefinedTiles: predefinedTiles)
                }
            }
            .onChange(of: viewModel.timeRemaining) { _, time in
                if time <= 5.0 && time > 0 {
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
                if geo.size.width > geo.size.height && viewModel.tiles.isEmpty {
                    viewModel.startGame(predefinedTiles: predefinedTiles)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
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
        HStack(spacing: 12) {
            Text("\(Int(ceil(viewModel.timeRemaining)))초")
                .font(.system(size: 16, weight: .black))
                .foregroundColor(.timerText)
                .frame(width: 60, height: 36)
                .background(Color.timerBg)
                .cornerRadius(18)
            
            GeometryReader { barGeo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.progressBg)
                    
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [.progressTop, .progressBottom]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: barGeo.size.width * CGFloat(viewModel.timeRemaining / viewModel.totalTime))
                        .animation(.linear(duration: 0.1), value: viewModel.timeRemaining)
                }
            }
            .frame(height: 16)
            .frame(maxHeight: .infinity, alignment: .center)
        }
        .padding(.horizontal, 40)
        .padding(.top, geo.safeAreaInsets.top > 0 ? geo.safeAreaInsets.top : 20)
        .frame(height: 60)
    }
    
    @ViewBuilder
    private func warningBorder() -> some View {
        if viewModel.timeRemaining <= 5.0 && viewModel.timeRemaining > 0 {
            RoundedRectangle(cornerRadius: 58, style: .continuous)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [.progressTop, .progressBottom]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 16
                )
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
                    // 재시작 패킷 송신 및 수신 로직 연동 처리
                    viewModel.sendRestartMessage()
                },
                onExitToLobby: {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        showScoreView = false
                    }
                }
            )
            .transition(.move(edge: .top).combined(with: .opacity))
            .zIndex(100)
        }
    }
}

#Preview(traits: .landscapeLeft) {
    GameView()
}
