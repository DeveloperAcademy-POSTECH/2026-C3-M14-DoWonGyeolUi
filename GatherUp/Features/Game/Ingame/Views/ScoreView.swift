import SwiftUI

// 중앙 사선 배너 도형 및 교차점 곡률, 화면 밖 연장선 적용
struct BannerShape: Shape {
    var splitRatio: CGFloat
    var isLeft: Bool
    
    var animatableData: CGFloat {
        get { splitRatio }
        set { splitRatio = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let offset: CGFloat = rect.height * 0.25
        let cornerRadius: CGFloat = 16
        let extend: CGFloat = 200 // 스프링 애니메이션 튕김 현상 방지용 바깥쪽 연장 수치
        
        if isLeft {
            let pTL = CGPoint(x: -extend, y: 0)
            let pTR = CGPoint(x: rect.width * splitRatio + offset, y: 0)
            let pBR = CGPoint(x: rect.width * splitRatio - offset, y: rect.height)
            let pBL = CGPoint(x: -extend, y: rect.height)
            
            path.move(to: pBL)
            path.addLine(to: pTL)
            path.addArc(tangent1End: pTR, tangent2End: pBR, radius: cornerRadius)
            path.addArc(tangent1End: pBR, tangent2End: pBL, radius: cornerRadius)
            path.closeSubpath()
        } else {
            let pTL = CGPoint(x: rect.width * splitRatio + offset, y: 0)
            let pTR = CGPoint(x: rect.width + extend, y: 0)
            let pBR = CGPoint(x: rect.width + extend, y: rect.height)
            let pBL = CGPoint(x: rect.width * splitRatio - offset, y: rect.height)
            
            path.move(to: pTR)
            path.addLine(to: pBR)
            path.addArc(tangent1End: pBL, tangent2End: pTL, radius: cornerRadius)
            path.addArc(tangent1End: pTL, tangent2End: pTR, radius: cornerRadius)
            path.closeSubpath()
        }
        return path
    }
}

// 회전 애니메이션 룰렛 컴포넌트
struct RouletteScore: View {
    let targetScore: Int
    let isSpinning: Bool
    @State private var offsetIndex: CGFloat = 0
    let digits: [Int]
    
    init(targetScore: Int, isSpinning: Bool) {
        self.targetScore = targetScore
        self.isSpinning = isSpinning
        
        var randoms = (0..<30).map { _ in Int.random(in: 0...16) }
        randoms.append(targetScore)
        self.digits = randoms
    }
    
    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                ForEach(0..<digits.count, id: \.self) { index in
                    Text("\(digits[index])")
                        .font(.system(size: 90, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: geo.size.width, height: geo.size.height)
                }
            }
            .offset(y: -offsetIndex * geo.size.height)
            .onChange(of: isSpinning) { _, spinning in
                if spinning {
                    withAnimation(.timingCurve(0.1, 0.85, 0.2, 1.0, duration: 3.2)) {
                        offsetIndex = CGFloat(digits.count - 1)
                    }
                }
            }
        }
        .frame(width: 110, height: 110)
        .clipped()
    }
}

// 팀 프로필 및 점수 묶음 컴포넌트
struct TeamScoreUI: View {
    let teamName: String
    let score: Int
    let isSpinning: Bool
    let isLeft: Bool
    let isLoser: Bool
    
    var body: some View {
        HStack(spacing: 30) {
            if isLeft {
                profileSection
                RouletteScore(targetScore: score, isSpinning: isSpinning)
            } else {
                RouletteScore(targetScore: score, isSpinning: isSpinning)
                profileSection
            }
        }
        .opacity(isLoser ? 0.4 : 1.0)
    }
    
    var profileSection: some View {
        ZStack(alignment: .bottom) {
            Circle()
                .fill(Color.white.opacity(0.8))
                .frame(width: 80, height: 80)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.gray.opacity(0.5))
                )
            
            Text(teamName)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(isLeft ? .redTile : .blueTile)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(Color.white)
                .cornerRadius(14)
                .offset(y: 12)
        }
        .padding(.bottom, 12)
    }
}

// 메인 스코어보드 뷰
struct ScoreView: View {
    @StateObject var viewModel: ScoreViewModel
    
    var onRestartGame: () -> Void
    var onExitToLobby: () -> Void
    var onExitToMain: () -> Void
    
    var splitRatio: CGFloat {
        if !viewModel.isRevealed { return 0.5 }
        if viewModel.redScore > viewModel.blueScore { return 0.65 }
        if viewModel.blueScore > viewModel.redScore { return 0.35 }
        return 0.5
    }
    
    var body: some View {
        ZStack {
            // 디바이스 전체 화면 배경 및 배너 레이어
            GeometryReader { geo in
                let redWins = viewModel.redScore > viewModel.blueScore
                let blueWins = viewModel.blueScore > viewModel.redScore
                
                let redHeight: CGFloat = (viewModel.isRevealed && redWins) ? 210 : 150
                let blueHeight: CGFloat = (viewModel.isRevealed && blueWins) ? 210 : 150
                
                let redScale: CGFloat = (viewModel.isRevealed && redWins) ? 1.4 : 1.0
                let blueScale: CGFloat = (viewModel.isRevealed && blueWins) ? 1.4 : 1.0
                
                ZStack {
                    Color.black.opacity(0.4)
                    
                    ZStack {
                        // 청팀 배너
                        ZStack {
                            BannerShape(splitRatio: splitRatio, isLeft: false)
                                .fill(Color.blueTile)
                                .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 4)
                            
                            TeamScoreUI(
                                teamName: "청팀",
                                score: viewModel.blueScore,
                                isSpinning: viewModel.isSpinning,
                                isLeft: false,
                                isLoser: viewModel.isRevealed && !blueWins && redWins
                            )
                            .scaleEffect(blueScale)
                            .position(x: geo.size.width * splitRatio + geo.size.width * (1 - splitRatio) / 2, y: blueHeight / 2)
                        }
                        .frame(width: geo.size.width, height: blueHeight)
                        .offset(x: viewModel.isBannerEntered ? 0 : geo.size.width)
                        .zIndex(blueWins ? 1 : 0)
                        
                        // 홍팀 배너
                        ZStack {
                            BannerShape(splitRatio: splitRatio, isLeft: true)
                                .fill(Color.redTile)
                                .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 4)
                            
                            TeamScoreUI(
                                teamName: "홍팀",
                                score: viewModel.redScore,
                                isSpinning: viewModel.isSpinning,
                                isLeft: true,
                                isLoser: viewModel.isRevealed && !redWins && blueWins
                            )
                            .scaleEffect(redScale)
                            .position(x: geo.size.width * (splitRatio / 2), y: redHeight / 2)
                        }
                        .frame(width: geo.size.width, height: redHeight)
                        .offset(x: viewModel.isBannerEntered ? 0 : -geo.size.width)
                        .zIndex(redWins ? 1 : 0)
                    }
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
                }
            }
            .ignoresSafeArea()
            
            // 컨트롤 버튼 UI 레이어
            ZStack {
                // 상단 타이틀
                VStack {
                    Text("최종결과")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 16)
                    Spacer()
                }
                .opacity(viewModel.isBannerEntered && !viewModel.isDismissing ? 1 : 0)
                .animation(.easeInOut(duration: 0.2), value: viewModel.isDismissing)
                
                // 우측 상단 닫기 버튼
                VStack {
                    HStack {
                        Spacer()
                        Button(action: {
                            viewModel.dismissSequence { onExitToMain() }
                        }) {
                            ZStack {
                                Circle().fill(Color.bgAsset).frame(width: 42, height: 42)
                                Image(systemName: "xmark")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "8B6B4A"))
                            }
                        }
                        .padding(.top, 16)
                        .padding(.trailing, 20)
                    }
                    Spacer()
                }
                .opacity(viewModel.isBannerEntered && !viewModel.isDismissing ? 1 : 0)
                .animation(.easeInOut(duration: 0.2), value: viewModel.isDismissing)
                
                // 우측 하단 컨트롤 버튼 레이아웃
                if viewModel.isRevealed && !viewModel.isDismissing {
                    VStack {
                        Spacer()
                        HStack(spacing: 10) {
                            Spacer()
                            Button(action: {
                                viewModel.dismissSequence { onExitToLobby() }
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "person.3.fill")
                                    Text("대기실")
                                }
                                .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                                .foregroundColor(Color(hex: "8B6B4A"))
                                .frame(width: 125, height: 48)
                                .background(Color.bgAsset)
                                .cornerRadius(16)
                            }
                            
                            Button(action: {
                                viewModel.dismissSequence { onRestartGame() }
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "arrow.counterclockwise")
                                    Text("다시하기")
                                }
                                .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                                .foregroundColor(.white)
                                .frame(width: 125, height: 48)
                                .background(Color.timerText)
                                .cornerRadius(16)
                            }
                        }
                        .padding(.bottom, 16)
                        .padding(.trailing, 20)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }
}

#Preview("홍팀 승리", traits: .landscapeLeft) {
    ScoreView(
        viewModel: ScoreViewModel(red: 11, blue: 5),
        onRestartGame: {},
        onExitToLobby: {},
        onExitToMain: {}
    )
}

#Preview("청팀 승리", traits: .landscapeLeft) {
    ScoreView(
        viewModel: ScoreViewModel(red: 6, blue: 10),
        onRestartGame: {},
        onExitToLobby: {},
        onExitToMain: {}
    )
}

#Preview("무승부", traits: .landscapeLeft) {
    ScoreView(
        viewModel: ScoreViewModel(red: 8, blue: 8),
        onRestartGame: {},
        onExitToLobby: {},
        onExitToMain: {}
    )
}
