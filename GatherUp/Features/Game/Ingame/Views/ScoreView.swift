import SwiftUI

// 화면을 대각선으로 분할하는 커스텀 도형
struct SlantedShape: Shape {
    // 홍팀과 청팀 영역의 분할 비율 (0.0 ~ 1.0)
    var splitRatio: CGFloat
    
    // splitRatio 변경 시 애니메이션 효과를 적용하기 위한 데이터
    var animatableData: CGFloat {
        get { splitRatio }
        set { splitRatio = newValue }
    }
    
    // 도형의 경로 정의
    func path(in rect: CGRect) -> Path {
        var path = Path()
        // 대각선 기울기 처리를 위한 오프셋 값
        let offset: CGFloat = 40
        path.move(to: CGPoint(x: rect.width * splitRatio + offset, y: 0))
        path.addLine(to: CGPoint(x: rect.width * splitRatio - offset, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: 0))
        return path
    }
}

// 게임 결과(점수)를 표시하는 메인 뷰
struct ScoreView: View {
    // 스코어 화면의 상태 관리 뷰 모델
    @StateObject var viewModel: ScoreViewModel
    
    // 게임 재시작 또는 화면 닫기 시 호출되는 클로저
    var onRestart: () -> Void
    
    // 홍팀과 청팀 영역의 동적 분할 비율 계산 프로퍼티
    var splitRatio: CGFloat {
        // 결과 공개 전에는 5:5 비율 유지
        if !viewModel.isRevealed { return 0.5 }
        // 홍팀 승리 시 홍팀 영역 확장 (6.5:3.5)
        if viewModel.redScore > viewModel.blueScore { return 0.65 }
        // 청팀 승리 시 청팀 영역 확장 (3.5:6.5)
        if viewModel.blueScore > viewModel.redScore { return 0.35 }
        // 무승부 시 5:5 비율 유지
        return 0.5
    }
    
    var body: some View {
        // 화면 크기 기반 레이아웃 구성
        GeometryReader { geo in
            ZStack {
                // 청팀 기본 배경색 (오른쪽 영역)
                Color.blueTile.ignoresSafeArea()
                
                // 홍팀 대각선 배경색 (왼쪽 영역)
                SlantedShape(splitRatio: splitRatio)
                    .fill(Color.redTile)
                    .ignoresSafeArea()
                
                // 패배한 팀 영역 어둡게 처리 (블랙 오버레이)
                ZStack {
                    if viewModel.redScore < viewModel.blueScore {
                        // 홍팀 패배 시 홍팀 영역 어둡게 처리
                        SlantedShape(splitRatio: splitRatio)
                            .fill(Color.black)
                    } else if viewModel.blueScore < viewModel.redScore {
                        // 청팀 패배 시 청팀 영역 어둡게 처리
                        Color.black
                            .mask(
                                Rectangle()
                                    .fill(style: FillStyle(eoFill: true))
                                    .overlay(SlantedShape(splitRatio: splitRatio).blendMode(.destinationOut))
                            )
                    }
                }
                .ignoresSafeArea()
                // 결과 공개 시 투명도 애니메이션 적용 (0.0 -> 0.3)
                .opacity(viewModel.isRevealed && (viewModel.redScore != viewModel.blueScore) ? 0.3 : 0.0)
                
                // 중앙 대결 표시 텍스트
                Text("VS")
                    .font(.system(size: 70, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 5)
                // 사선 분할 비율에 맞춰 위치 동적 이동
                    .position(x: geo.size.width * splitRatio, y: geo.size.height / 2)
                    .zIndex(10)
                
                // 홍팀 점수 및 승리 표시 뷰
                TeamScoreView(
                    teamName: "홍팀",
                    score: viewModel.redScore,
                    isSpinning: $viewModel.isSpinning,
                    isRevealed: viewModel.isRevealed,
                    isWinner: viewModel.redScore > viewModel.blueScore,
                    isTie: viewModel.redScore == viewModel.blueScore
                )
                // 홍팀 영역 중앙에 위치
                .position(x: geo.size.width * (splitRatio / 2), y: geo.size.height / 2)
                
                // 청팀 점수 및 승리 표시 뷰
                TeamScoreView(
                    teamName: "청팀",
                    score: viewModel.blueScore,
                    isSpinning: $viewModel.isSpinning,
                    isRevealed: viewModel.isRevealed,
                    isWinner: viewModel.blueScore > viewModel.redScore,
                    isTie: viewModel.redScore == viewModel.blueScore
                )
                // 청팀 영역 중앙에 위치
                .position(x: geo.size.width * splitRatio + geo.size.width * (1 - splitRatio) / 2, y: geo.size.height / 2)
                
                // 결과 공개 후 하단 컨트롤 버튼 표시
                if viewModel.isRevealed {
                    HStack(spacing: 16) {
                        // 대기실 이동 버튼
                        Button(action: { /* 대기실 이동 로직 */ }) {
                            Text("대기실")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.timerText)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                                .background(Color.bgAsset)
                                .cornerRadius(12)
                        }
                        
                        // 게임 재시작 버튼
                        Button(action: { onRestart() }) {
                            Text("↻ 다시하기")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                                .background(Color.timerText)
                                .cornerRadius(12)
                        }
                    }
                    // 우측 하단 배치 및 등장 애니메이션 설정
                    .position(x: geo.size.width - 160, y: geo.size.height - 50)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    
                    // 화면 닫기 버튼
                    Button(action: { onRestart() }) {
                        ZStack {
                            Circle()
                                .fill(Color.timerBg)
                                .frame(width: 36, height: 36)
                            
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.timerText)
                        }
                    }
                    // 우측 상단 배치 및 등장 애니메이션 설정
                    .position(x: geo.size.width - 40, y: 40)
                    .transition(.opacity)
                }
            }
        }
    }
}

// 개별 팀의 점수와 승패 상태를 표시하는 뷰
struct TeamScoreView: View {
    let teamName: String
    let score: Int
    @Binding var isSpinning: Bool // 점수 룰렛 회전 상태
    let isRevealed: Bool         // 결과 공개 여부
    let isWinner: Bool           // 승리 여부
    let isTie: Bool              // 무승부 여부
    
    var body: some View {
        VStack(spacing: 20) {
            // 결과 공개 상태에 따른 승리/무승부 텍스트 표시
            if isRevealed && isWinner {
                // 승리 팀 텍스트 표시 및 애니메이션
                Text("승리!")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                // 주황색 두꺼운 테두리 효과
                    .shadow(color: .timerText, radius: 1, x: 2, y: 2)
                    .shadow(color: .timerText, radius: 1, x: -2, y: 2)
                    .shadow(color: .timerText, radius: 1, x: 2, y: -2)
                    .shadow(color: .timerText, radius: 1, x: -2, y: -2)
                // 크기 및 투명도 팝업 전환 효과
                    .transition(.scale(scale: 0.1).combined(with: .opacity))
                    .offset(y: -10)
            } else if isRevealed && isTie {
                // 무승부 텍스트 표시
                Text("무승부")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .transition(.scale(scale: 0.1).combined(with: .opacity))
            } else {
                // 자리 유지용 숨김 텍스트
                Text("승리!")
                    .font(.system(size: 40, weight: .black))
                    .opacity(0)
            }
            
            // 팀 이름 표시
            Text(teamName)
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(.white)
            
            // 3자리 점수 룰렛 표시 영역
            HStack(spacing: 10) {
                // 백의 자리
                RouletteDigit(targetDigit: (score / 100) % 10, isSpinning: $isSpinning)
                // 십의 자리
                RouletteDigit(targetDigit: (score / 10) % 10, isSpinning: $isSpinning)
                // 일의 자리
                RouletteDigit(targetDigit: score % 10, isSpinning: $isSpinning)
            }
        }
        // 결과 공개 시 패배 팀 흐릿하게 처리 및 크기 축소 애니메이션
        .opacity(isRevealed && !isWinner && !isTie ? 0.6 : 1.0)
        .scaleEffect(isRevealed && !isWinner && !isTie ? 0.9 : 1.0)
    }
}
