import SwiftUI

struct IntroView: View {
    
    @StateObject private var viewModel = IntroViewModel()
    @State private var hasStarted = false
    
    //누가 시작했는지 (타일 배열 생성 기준) 판단
    let isHostDeprecated: Bool
    
    
    var onExitToLobby: () -> Void
    //세션 종료를 관리하는 파일까지 콜백하기 위해 필요함.
    var onExitToMain: () -> Void
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.bgAsset.ignoresSafeArea()
                
                if viewModel.currentPhase == .countdown {
                    let scaleRatio = min(
                        geo.size.width / 800,
                        geo.size.height / 400
                    )
                    
                    ZStack {
                        ForEach(Array(viewModel.gameTiles.prefix(viewModel.visibleTileCount))) { tile in
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "C7C7C7"))
                                .frame(width: 80, height: 80)
                                .rotationEffect(.degrees(tile.rotationAngle))
                                .position(x: tile.boardX, y: tile.boardY)
                                .transition(.scale(scale: 0.5).combined(with: .opacity))
                        }
                    }
                    .frame(width: 800, height: 400)
                    .scaleEffect(scaleRatio)
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
                    
                    Color.bgAsset.opacity(0.7).ignoresSafeArea()
                }
                
                ZStack {
                    switch viewModel.currentPhase {
                    case .title:
                        Text("타일을 뒤집어라!")
                            .font(.custom("TmoneyRoundWind-ExtraBold", size: 60))
                            .foregroundColor(.white)
                            .shadow(color: .timerText, radius: 2, x: 4, y: 4)
                            .shadow(color: .timerText, radius: 2, x: -4, y: 4)
                            .shadow(color: .timerText, radius: 2, x: 4, y: -4)
                            .shadow(color: .timerText, radius: 2, x: -4, y: -4)
                            .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 5)
                            .transition(.opacity)
                        
                    case .rules:
                        ZStack {
                            
                            HStack(spacing: 16) {
                                //                                Circle()
                                //                                    .fill(Color.timerText)
                                //                                    .frame(width: 48, height: 48)
                                //                                    .overlay(
                                //                                        Text("1")
                                //                                            .font(.system(size: 24, weight: .bold))
                                //                                            .foregroundColor(.white)
                                //                                    )
                                
                                //
                                Text("시간 안에 더 많은 타일을 차지한 팀이 승리")
                                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 28))
                                    .foregroundColor(.timerText)
                            }
                            .padding(.leading, 60)
                            .padding(.trailing, 64)
                            .padding(.vertical, 20)
                            .background(Color.white)
                            .cornerRadius(50)
                            .overlay(
                                RoundedRectangle(cornerRadius: 50)
                                    .stroke(Color.timerText, lineWidth: 6)
                            )
                            .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 5)
                            
                            VStack {
                                Spacer()
                                
                                HStack {
                                    Spacer()
                                    LottieView(animationName: "FlippingCharacter")
                                        .frame(width: 120, height: 120)
                                        .scaleEffect(0.65)
                                        .padding(.trailing, 3 )
                                        .padding(.bottom, 30)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .transition(.scale(scale: 0.8).combined(with: .opacity))
                        
                    case .countdown:
                        Text(viewModel.countdownText)
                            .font(.system(size: viewModel.countdownText == "시작!" ? 100 : 120, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .timerText, radius: 2, x: 4, y: 4)
                            .shadow(color: .timerText, radius: 2, x: -4, y: 4)
                            .shadow(color: .timerText, radius: 2, x: 4, y: -4)
                            .shadow(color: .timerText, radius: 2, x: -4, y: -4)
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 10)
                            .id(viewModel.countdownText)
                            .transition(.scale(scale: 0.5).combined(with: .opacity))
                        
                    case .finished:
                        GameView( onExitToLobby: {
                            onExitToLobby()
                        },
                                  onExitToMain: {
                            onExitToMain()
                        },
                                  gameTiles: viewModel.gameTiles,
                                  // 하위 뷰에서 전달된 신규 원본 타일 데이터 수신 및 적용
                                  onRestartToIntro: { restartTiles in
                            // 수신된 신규 타일 배열 데이터 갱신
                            viewModel.gameTiles = restartTiles
                            // 카운트다운 재시작 호출
                            viewModel.restartCountdown()
                        }
                        )
                        .transition(.opacity)
                        .zIndex(100)
                    }
                }
            }
            .onAppear {
                SoundManager.instance.pauseSound()
                
                guard !hasStarted else { return }
                hasStarted = true
                
                if isHostDeprecated {
                    // 가상 보드판 로직 적용에 따른 사이즈 파라미터 생략
                    viewModel.generateTiles(isHost: true)
                } else {
                    //sharePlayManager 리팩토링 후 그쪽에서 타일 배열 상태를 받아와야 함.
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    viewModel.startSequence()
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview(traits: .landscapeLeft) {
    IntroView(isHostDeprecated: true, onExitToLobby: {}, onExitToMain: {})
}
