import SwiftUI

// 게임 내에서 사용하는 커스텀 색상 정의
extension Color {
    static let bgAsset = Color(hex: "F3EBCA")
    static let timerBg = Color(hex: "FCFAF3")
    static let timerText = Color(hex: "F76E0B")
    static let redTile = Color(hex: "E34242")
    static let blueTile = Color(hex: "4272E3")
    static let progressBg = Color(hex: "D9D9D9")
    static let progressTop = Color(hex: "FF8D28")
    static let progressBottom = Color(hex: "F76E0B")
    
    // 헥스(Hex) 코드를 RGB 값으로 변환하여 색상을 생성하는 초기화 메서드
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

// 본 게임의 UI 및 사용자 상호작용을 담당하는 뷰
struct GameView: View {
    // 게임 로직 및 상태를 관리하는 뷰 모델
    @StateObject private var viewModel = GameViewModel()
    // 타이머 5초 이하일 때 경고 테두리의 깜빡임 상태
    @State private var isBlinking = false
    // 게임 종료 후 스코어 화면 표시 여부 상태
    @State private var showScoreView = false
    
    // 인트로 화면에서 미리 계산되어 전달받은 타일 배치 데이터
    var predefinedTiles: [GameTile] = []
    
    // 게임 재시작 시 인트로 화면의 카운트다운을 원격 제어하기 위한 콜백 클로저
    var onRestartToIntro: () -> Void = {}
    
    var body: some View {
        // 기기 화면 크기를 측정하여 유동적인 레이아웃을 구성하는 컨테이너
        GeometryReader { geo in
            ZStack(alignment: .top) {
                // 전체 배경색 설정
                Color.bgAsset.ignoresSafeArea()
                
                // 가상 보드판 축소/확대 비율 계산 (기기 화면에 꽉 차도록)
                let scaleRatio = min(
                    geo.size.width / viewModel.boardSize.width,
                    geo.size.height / viewModel.boardSize.height
                )
                
                // 타일 배치 영역 (가상 보드판)
                ZStack {
                    // 뷰 모델의 타일 배열을 순회하며 개별 타일 렌더링
                    ForEach(viewModel.tiles) { tile in
                        RoundedRectangle(cornerRadius: 16)
                            .fill(tile.color == .red ? Color.redTile : Color.blueTile)
                            .frame(width: 80, height: 80)
                        // 팀 색상에 따라 0도(앞면) 또는 180도(뒷면) 3D 회전 적용
                            .rotation3DEffect(
                                .degrees(tile.color == .red ? 0 : 180),
                                axis: (x: 0.0, y: 1.0, z: 0.0)
                            )
                        // 타일 고유의 무작위 2D 기울기 적용
                            .rotationEffect(.degrees(tile.rotationAngle))
                        // 가상 보드판 기준의 절대 좌표로 배치
                            .position(x: tile.boardX, y: tile.boardY)
                        // 타일 터치 시 스프링 애니메이션과 함께 뒤집기 로직 실행
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                    viewModel.flipTile(id: tile.id)
                                }
                            }
                    }
                }
                // 가상 보드판 고정 크기 800x400 강제 할당
                .frame(width: viewModel.boardSize.width, height: viewModel.boardSize.height)
                // 실제 기기 화면에 맞게 통째로 스케일링
                .scaleEffect(scaleRatio)
                // 현재 기기 화면의 정중앙에 배치
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
                
                // 상단 타이머 및 프로그레스 바 영역
                HStack(spacing: 12) {
                    Text("\(Int(ceil(viewModel.timeRemaining)))초")
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(.timerText)
                        .frame(width: 60, height: 36)
                        .background(Color.timerBg)
                        .cornerRadius(18)
                    
                    // 남은 시간에 비례하여 너비가 줄어드는 프로그레스 바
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
                            // 현재 남은 시간 비율을 계산하여 너비 조절
                                .frame(width: barGeo.size.width * CGFloat(viewModel.timeRemaining / viewModel.totalTime))
                                .animation(.linear(duration: 0.1), value: viewModel.timeRemaining)
                        }
                    }
                    .frame(height: 16)
                    .frame(maxHeight: .infinity, alignment: .center) // 프로그레스 바의 중심축 틀어짐 방지
                }
                .padding(.horizontal, 40)
                .padding(.top, geo.safeAreaInsets.top > 0 ? geo.safeAreaInsets.top : 20)
                .frame(height: 60)
                
                // 남은 시간이 5초 이하일 때 나타나는 화면 테두리 경고 효과
                if viewModel.timeRemaining <= 5.0 && viewModel.timeRemaining > 0 {
                    // 화면 가장자리 곡률(58)에 맞춘 둥근 테두리 생성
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
                    // isBlinking 상태에 따라 투명도를 변경하여 깜빡임 효과 구현
                        .opacity(isBlinking ? 1.0 : 0.5)
                }
                
                // 게임 종료 시 나타나는 오버레이 화면
                if viewModel.isGameOver {
                    // 전체 화면을 어둡게 덮는 반투명 검은색 배경
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                    
                    // 게임 종료 안내 문구
                    Text("게임 종료!")
                        .font(.system(size: 80, weight: .black))
                        .foregroundColor(.white)
                    // 8방향의 그림자를 중첩하여 매끄럽고 두꺼운 외곽선 효과 구현
                        .shadow(color: .progressBottom, radius: 2, x:  3, y:  0)
                        .shadow(color: .progressBottom, radius: 2, x: -3, y:  0)
                        .shadow(color: .progressBottom, radius: 2, x:  0, y:  3)
                        .shadow(color: .progressBottom, radius: 2, x:  0, y: -3)
                        .shadow(color: .progressBottom, radius: 2, x:  2, y:  2)
                        .shadow(color: .progressBottom, radius: 2, x: -2, y: -2)
                        .shadow(color: .progressBottom, radius: 2, x:  2, y: -2)
                        .shadow(color: .progressBottom, radius: 2, x: -2, y:  2)
                    // 하단으로 떨어지는 입체 그림자 추가
                        .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 10)
                        .position(x: geo.size.width / 2, y: geo.size.height / 2)
                        .transition(.scale(scale: 0.5).combined(with: .opacity))
                }
                
                // 최종 점수를 보여주는 스코어 화면 호출 레이어
                if showScoreView {
                    ScoreView(viewModel: ScoreViewModel(red: viewModel.finalRedScore, blue: viewModel.finalBlueScore)) {
                        // 스코어 화면에서 다시하기 버튼 클릭 시 실행되는 클로저
                        withAnimation(.easeInOut(duration: 0.5)) {
                            showScoreView = false
                        }
                        // 스코어 화면이 닫히는 애니메이션 완료 후 상위 인트로 컴포넌트로 제어권 전달
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            onRestartToIntro()
                        }
                    }
                    // 화면 위에서 아래로 떨어지는 트랜지션 효과 적용
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(100)
                }
            }
            // 화면 크기 변화(가로/세로 전환 등) 감지 시 게임 시작 로직 실행
            .onChange(of: geo.size) { _, newSize in
                if newSize.width > newSize.height && viewModel.tiles.isEmpty {
                    // 가상 보드판 로직 적용으로 인해 사이즈 파라미터 제외
                    viewModel.startGame(predefinedTiles: predefinedTiles)
                }
            }
            // 타이머 시간 변화를 감지하여 5초 이하일 때 깜빡임 애니메이션 반복 실행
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
            // 게임 종료 상태 변경 감지 시 3초 대기 후 스코어 화면 호출
            .onChange(of: viewModel.isGameOver) { _, isOver in
                if isOver {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            showScoreView = true
                        }
                    }
                }
            }
            // 뷰가 나타날 때 게임 초기 설정 실행
            .onAppear {
                if geo.size.width > geo.size.height && viewModel.tiles.isEmpty {
                    // 가상 보드판 로직 적용으로 인해 사이즈 파라미터 제외
                    viewModel.startGame(predefinedTiles: predefinedTiles)
                }
            }
        }
        // 이전 버튼 및 기본 내비게이션 바 오버레이 가리기 컨트롤
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
    }
}

#Preview(traits: .landscapeLeft) {
    GameView()
}
