import SwiftUI

// 팀 구분을 위한 Bool 방식 (기존 스타일 유지)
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
        let extend: CGFloat = 200
        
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
                    Text(String(format: "%02d", digits[index]))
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
        .frame(width: 130, height: 110)
        .clipped()
    }
}

// 반만 잘라주는 마스크
struct BottomOnlyMask: Shape {
    var isLoser: Bool = false
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let heightRatio: CGFloat = isLoser ? 1.27 : 1.1
        let yOffset: CGFloat = isLoser ? -44 : -20
        
        path.addEllipse(
            in: CGRect(
                x: 0,
                y: yOffset,
                width: rect.width,
                height: rect.height * heightRatio
            )
        )
        
        return path
    }
}

//loser 전용 (위로 날아가는 거 고려한 여유 mask)
struct BottomOnlyMaskForLoser: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        path.addEllipse(
            in: CGRect(
                x: 0,
                y: -30,
                width: rect.width,
                height: rect.height * 1.2
            )
        )
        
        return path
    }
}

struct TeamScoreUI: View {
    let teamName: String
    let imageName: String
    let score: Int
    let isSpinning: Bool
    let isLeft: Bool
    let isLoser: Bool
    let isTie: Bool // 무승부 여부
    let isRevealed: Bool
    
    
    var body: some View {
        HStack(spacing: 30) {
            if isLeft {
                profileSection
                RouletteScore(targetScore: score, isSpinning: isSpinning)
                    .opacity(isLoser ? 0.4 : 1.0)
            } else {
                RouletteScore(targetScore: score, isSpinning: isSpinning)
                    .opacity(isLoser ? 0.4 : 1.0)
                profileSection
            }
        }
    }
    
    private var characterView: some View {
        Group {
            if !isRevealed {
                LottieView(animationName: isLeft ? "red-team" : "Wink_blue")
            }
            else if isTie {
                LottieView(animationName: isLeft ? "red-team" : "Wink_blue")
            }
            else if isLoser {
                LottieView(animationName: isLeft ? "Lose_red" : "Lose_blue")
            }
            else {
                LottieView(animationName: isLeft ? "Win_red" : "Win_blue")
            }
        }
        .frame(width: 90, height: 90)
    }
    
    var profileSection: some View {
        ZStack(alignment: .bottom) {
            
            ZStack {
                // 흰색 배경 원은 제자리에 고정합니다.
                Circle()
                    .fill(Color.white.opacity(0.8))
                
                characterView
                    .offset(y: isLoser ? -70 : 0)
                    .mask(
                        BottomOnlyMask(isLoser: isLoser)
                        
                            .frame(width: isLoser ? 290 : 100, height: isLoser ? 208 : 125)
                            .offset(y: isLoser ? -90 : 0)
                    )
            }
            .frame(width: 100, height: 100)
            
            Text(teamName)
                .font(.custom("TmoneyRoundWind-ExtraBold", size: 18))
                .foregroundColor(isLeft ? .redTile : .blueTile)
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(Color.white)
                .cornerRadius(16)
                .offset(y: 16)
        }
        .padding(.bottom, 16)
    }
}

struct ScoreView: View {
    @StateObject var viewModel: ScoreViewModel
    var onRestartGame: () -> Void
    var onExitToLobby: () -> Void
    var onExitToMain: () -> Void
    
    var splitRatio: CGFloat {
        if !viewModel.isRevealed { return 0.5 }
        if viewModel.redScore > viewModel.blueScore { return 0.55 }
        if viewModel.blueScore > viewModel.redScore { return 0.45 }
        return 0.5
    }
    
    //빵빠레를 위한 이긴 팀 판별 (홍팀: true, 청팀: false, 무승부: nil)
    var isRedWinning: Bool? {
        if !viewModel.isRevealed { return nil }
        if viewModel.redScore > viewModel.blueScore { return true }
        if viewModel.blueScore > viewModel.redScore { return false }
        return nil
    }
    
    var body: some View {
        ZStack {
            // 레이어 1: 배경 및 배너
            GeometryReader { geo in
                let redWins = viewModel.redScore > viewModel.blueScore
                let blueWins = viewModel.blueScore > viewModel.redScore
                let isTie = viewModel.redScore == viewModel.blueScore
                let redHeight: CGFloat = viewModel.isRevealed ? (redWins ? 210 : (isTie ? 180 : 150)) : 150
                let blueHeight: CGFloat = viewModel.isRevealed ? (blueWins ? 210 : (isTie ? 180 : 150)) : 150
                let redScale: CGFloat = viewModel.isRevealed ? (redWins ? 1.4 : (isTie ? 1.2 : 1.0)) : 1.0
                let blueScale: CGFloat = viewModel.isRevealed ? (blueWins ? 1.4 : (isTie ? 1.2 : 1.0)) : 1.0
                
                
                
                ZStack {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                    ZStack {
                        // 청팀
                        ZStack {
                            BannerShape(splitRatio: splitRatio, isLeft: false)
                                .fill(Color.blueTile)
                                .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 4)
                            TeamScoreUI(
                                teamName: "청팀",
                                imageName: "blueProfile",
                                score: viewModel.blueScore,
                                isSpinning: viewModel.isSpinning,
                                isLeft: false,
                                isLoser: viewModel.isRevealed && !blueWins && !isTie,
                                isTie: isTie,
                                isRevealed: viewModel.isRevealed
                            )
                            
                            .scaleEffect(blueScale)
                            .position(x: geo.size.width * splitRatio + geo.size.width * (1 - splitRatio) / 2, y: blueHeight / 2)
                        }
                        .frame(width: geo.size.width, height: blueHeight)
                        .offset(x: viewModel.isBannerEntered ? 0 : geo.size.width)
                        .zIndex(blueWins ? 1 : 0)
                        .animation(.spring(response: 0.38, dampingFraction: 0.55), value: viewModel.isRevealed)
                        
                        // 홍팀
                        ZStack {
                            BannerShape(splitRatio: splitRatio, isLeft: true)
                                .fill(Color.redTile)
                                .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 4)
                            TeamScoreUI(
                                teamName: "홍팀",
                                imageName: "redProfile",
                                score: viewModel.redScore,
                                isSpinning: viewModel.isSpinning,
                                isLeft: true,
                                isLoser: viewModel.isRevealed && !redWins && !isTie,
                                isTie: isTie,
                                isRevealed: viewModel.isRevealed
                            )
                            
                            .scaleEffect(redScale)
                            .position(x: geo.size.width * (splitRatio / 2), y: redHeight / 2)
                        }
                        .frame(width: geo.size.width, height: redHeight)
                        .offset(x: viewModel.isBannerEntered ? 0 : -geo.size.width)
                        .zIndex(redWins ? 1 : 0)
                        .animation(.spring(response: 0.38, dampingFraction: 0.55), value: viewModel.isRevealed)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    //                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
                }
            }
            .ignoresSafeArea()
            
            //레이어 2: 빵빠레 (배너보다 위, 버튼보다 아래 배치)
            if let isRed = isRedWinning {
                ConfettiView(isRedWinning: isRed)
            }
            
            // 레이어 3: 버튼 및 텍스트
            ZStack {
                VStack {
                    Text("최종결과")
                        .font(.custom("TmoneyRoundWind-ExtraBold", size: 20))
                        .foregroundColor(.white)
                        .padding(.top, 16)
                    Spacer()
                }
                .opacity(viewModel.isBannerEntered && !viewModel.isDismissing ? 1 : 0)
                
                if viewModel.isRevealed && !viewModel.isDismissing {
                    VStack {
                        Spacer()
                        HStack(spacing: 10) {
                            Spacer()
                            Button(action: { viewModel.dismissSequence { onExitToLobby() } }) {
                                HStack(spacing: 8) { Image(systemName: "person.3.fill"); Text("대기실") }
                                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                                    .foregroundColor(Color(hex: "8B6B4A"))
                                    .frame(width: 125, height: 48)
                                    .background(Color.bgAsset)
                                    .cornerRadius(16)
                            }
                            Button(action: { viewModel.dismissSequence { onRestartGame() } }) {
                                HStack(spacing: 8) { Image(systemName: "arrow.counterclockwise"); Text("다시하기") }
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
        .onAppear {
            SoundManager.instance.pauseSound()
        }
        .ignoresSafeArea()
        
        .compositingGroup()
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
