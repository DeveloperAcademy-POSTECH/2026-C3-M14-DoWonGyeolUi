//
//  MainView.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//
//  메인페이지 UI

import SwiftUI
import GroupActivities

struct MainView: View {
    @StateObject private var lobbyVM = LobbyViewModel()
    
    // SharePlay Sheet 보여줄지 여부
    @State private var showSharePlaySheet = false
    
    // 메인 화면에서 온보딩을 띄울지 여부
    @State private var isOnboardingPresented = true
    
    // 음소거 여부 불러오기 위한 상태 변수
    @State private var soundManager = SoundManager.instance
    
    @State private var isScaled = false
    @State private var hasPlayedIntro = false
    
    // 나중에 삭제!!!
    init(isOnboardingPresented: Bool = true) {
        
        _isOnboardingPresented = State(initialValue: isOnboardingPresented)
        
    }
    //////////
    
    private func startIntroAnimation() {
        isScaled = false

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            withAnimation(.easeOut(duration: 1.0)) {
                isScaled = true
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                
                
                Image("MainPageBG")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack {
                    
                    // 상단 버튼 영역 (도움말, 음소거)
                    HStack {
                        Spacer()
                        HStack(spacing: 14) {
                            
                            // 온보딩 보여주는 버튼
                            Button {
                                isOnboardingPresented = true
                            } label: {
                                Image(systemName: "questionmark")
                                    .font(.system(size: 20))
                                    .foregroundColor(.black)
                                    .frame(width: 34, height: 34)
                                    .background(Color.white)
                                    .clipShape(Circle())
                            }
                            
                            // BGM 컨트롤 버튼 : 누르면 음소거 활성화/비활성화
                            Button {
                                soundManager.toggleMute()
                            } label: {
                                Image(
                                    systemName: soundManager.isMuted
                                    ? "speaker.slash.fill"
                                    : "speaker.wave.2.fill"
                                )
                                .font(.system(size: 20))
                                .foregroundColor(.black)
                                .frame(width: 34, height: 34)
                                .background(Color.white)
                                .clipShape(Circle())
                            }
                        }
                    }
                    .padding(.top, 50)
                    .padding(.trailing, 16)
                    
                    Spacer().frame(height: 20)   // 상단 버튼들과메인 로고 간격
                    
                    // 메인 로고 (모여라!) 이미지
                    Image("MainLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 304, height: 218)
                    
                    Spacer().frame(height: 96)   // 메인 로고와 캐릭터 간격
                    
                    // 캐릭터 이미지
                    ZStack {
                        
                        LottieView(animationName: "Run")
                            .frame(width: 304, height: 218)
                    }
                    .scaleEffect(isScaled ? 1.0 : 0.3)
//                    .opacity(isScaled ? 1.0 : 0.0)
                    .animation(.easeOut(duration: 2.6), value: isScaled)
                    
                    Spacer()    // 캐릭터와 쉐어플레이 버튼 간격
                    
                    // SharePlay 버튼
                    Button {
                        
                        Task {
                            do {
                                _ = try await GatherUpActivity().activate()
                                showSharePlaySheet = true
                            } catch {
                                print("SharePlay activation failed:", error)
                            }
                        }
                        
                    } label: {
                        
                        HStack(spacing: 12) {
                            Image(systemName: "shareplay")
                            Text("SharePlay")
                        }
                        .font(.title3)
                        .frame(width: 175, height: 49)
                        .foregroundColor(.white)
                        .background(Color.black)
                        .cornerRadius(12)
                    }
                    
                    .padding(.bottom, 70)
                }
                
                .frame(maxHeight: .infinity)
                
                if isOnboardingPresented {
                    OnboardingView {
                        withAnimation {
                            isOnboardingPresented = false
                        }

                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            if !hasPlayedIntro {
                                hasPlayedIntro = true
                                startIntroAnimation()
                            }
                        }
                    }
                }
            }
            
            // LobbyView로 라우팅 (SharePlay 연결 완료 시)
            .navigationDestination(isPresented: $lobbyVM.isSessionActive) {
                LobbyView(lobbyVM: lobbyVM)
            }
            
            // SharePlay 참여자 초대 UI
            .sheet(isPresented: $showSharePlaySheet) {
                ActivitySharingViewController(activity: GatherUpActivity())
            }
            
            .onChange(of: lobbyVM.isSessionActive) { _, isActive in
                if isActive {
                    showSharePlaySheet = false
                    isOnboardingPresented = false
                }
            }
            
        }
    }
}

#Preview {
    MainView()
}

#Preview("온보딩X") {
    MainView(isOnboardingPresented: false)
}
