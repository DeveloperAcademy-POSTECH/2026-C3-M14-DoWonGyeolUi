import SwiftUI

// 인트로 화면의 전체적인 UI와 전환 흐름을 담당하는 뷰
struct IntroView: View {
    
    let predefinedTiles: [GameTile]
    
    // 인트로 진행 상태와 데이터를 관리하는 뷰 모델 객체
    @StateObject private var viewModel = IntroViewModel()
    // 뷰가 나타날 때 인트로 시퀀스가 중복 실행되지 않도록 막는 상태 변수
    @State private var hasStarted = false
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // 게임의 기본 배경색을 안전 영역 밖까지 가득 채움
                Color.bgAsset.ignoresSafeArea()
                
                // 카운트다운 단계일 경우 뒤에 회색 타일 배경 렌더링
                if viewModel.currentPhase == .countdown {
                    // 본 게임과 동일하게 800x400 가상 보드판을 화면에 맞게 스케일링하는 비율 계산
                    let scaleRatio = min(
                        geo.size.width / 800,
                        geo.size.height / 400
                    )
                    
                    ZStack {
                        // 현재까지 공개되어야 할 개수만큼만 배열을 잘라서 임시 타일 생성
                        ForEach(Array(viewModel.generatedTiles.prefix(viewModel.visibleTileCount))) { tile in
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "C7C7C7"))
                                .frame(width: 80, height: 80)
                                .rotationEffect(.degrees(tile.rotationAngle))
                            // 가상 보드판 기준의 절대 좌표로 배치 (relativeX -> boardX로 수정)
                                .position(x: tile.boardX, y: tile.boardY)
                                .transition(.scale(scale: 0.5).combined(with: .opacity))
                        }
                    }
                    // 가상 보드판 고정 크기 800x400 강제 할당
                    .frame(width: 800, height: 400)
                    // 실제 기기 화면에 맞게 통째로 스케일링
                    .scaleEffect(scaleRatio)
                    // 현재 기기 화면의 정중앙에 배치
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
                    
                    // 중앙의 글씨가 잘 보이도록 전체 화면에 반투명한 레이어 추가
                    Color.bgAsset.opacity(0.7).ignoresSafeArea()
                }
                
                // 현재 진행 단계에 따라 중앙에 표시될 UI 요소 결정
                ZStack {
                    switch viewModel.currentPhase {
                    case .title:
                        // 게임 타이틀 표시 단계
                        Text("타일을 뒤집어라!")
                            .font(.system(size: 60, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        // 8방향의 그림자를 겹쳐서 주황색 테두리 효과 연출
                            .shadow(color: .timerText, radius: 2, x: 4, y: 4)
                            .shadow(color: .timerText, radius: 2, x: -4, y: 4)
                            .shadow(color: .timerText, radius: 2, x: 4, y: -4)
                            .shadow(color: .timerText, radius: 2, x: -4, y: -4)
                        // 바닥에 깔리는 반투명한 검은색 입체 그림자
                            .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 5)
                        // 투명도가 서서히 변하는 페이드인 및 페이드아웃 효과 적용
                            .transition(.opacity)
                        
                    case .rules:
                        // 게임 규칙 설명 표시 단계
                        HStack(spacing: 16) {
                            // 왼쪽 숫자 배지 디자인
                            Circle()
                                .fill(Color.timerText)
                                .frame(width: 48, height: 48)
                                .overlay(Text("1").font(.system(size: 24, weight: .bold)).foregroundColor(.white))
                            
                            // 규칙 설명 텍스트
                            Text("시간 안에 더 많은 타일을 차지한 팀이 승리")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.timerText)
                        }
                        .padding(.leading, 12)
                        .padding(.trailing, 32)
                        .padding(.vertical, 12)
                        .background(Color.white)
                        .cornerRadius(50)
                        // 규칙 설명 박스 바깥에 주황색 테두리 선 추가
                        .overlay(RoundedRectangle(cornerRadius: 50).stroke(Color.timerText, lineWidth: 6))
                        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 5)
                        // 크기가 커지면서 나타나는 팝업 형태의 전환 효과
                        .transition(.scale(scale: 0.8).combined(with: .opacity))
                        
                    case .countdown:
                        // 카운트다운 숫자 및 시작 문구 표시 단계
                        Text(viewModel.countdownText)
                        // 시작 문구일 때는 크기를 줄이고, 숫자일 때는 키우는 동적 폰트 크기 설정
                            .font(.system(size: viewModel.countdownText == "시작!" ? 100 : 120, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .timerText, radius: 2, x: 4, y: 4)
                            .shadow(color: .timerText, radius: 2, x: -4, y: 4)
                            .shadow(color: .timerText, radius: 2, x: 4, y: -4)
                            .shadow(color: .timerText, radius: 2, x: -4, y: -4)
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 10)
                        // 글자 내용이 바뀔 때마다 SwiftUI가 새로운 뷰로 인식하여 애니메이션을 강제 실행하도록 설정
                            .id(viewModel.countdownText)
                            .transition(.scale(scale: 0.5).combined(with: .opacity))
                        
                    case .finished:
                        // 인트로 종료 후 본 게임 화면 호출 단계
                        // 인트로 화면에서 미리 계산해둔 타일 좌표 데이터를 본 게임에 주입하고 재시작 액션 연결
                        GameView(predefinedTiles: viewModel.generatedTiles, onRestartToIntro: {
                            viewModel.generatedTiles = predefinedTiles
                        })
                        .transition(.opacity)
                        // 다른 UI 요소들보다 항상 가장 위에 렌더링되도록 우선순위 설정
                        .zIndex(100)
                    }
                }
            }
            .onAppear {
                guard !hasStarted else { return }
                
                hasStarted = true
                
                if predefinedTiles.isEmpty {
                    viewModel.generateTiles(in: geo.size)
                } else {
                    viewModel.generatedTiles = predefinedTiles
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    viewModel.startSequence()
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

// 프리뷰 코드
#Preview(traits: .landscapeLeft) {
    // 프리뷰 확인을 위해 빈 배열의 초기값을 주입
    IntroView(predefinedTiles: [])
}
