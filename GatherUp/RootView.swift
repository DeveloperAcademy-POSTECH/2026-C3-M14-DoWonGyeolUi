//
//  RootView.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//
//  앱 Flow 관리 파일



import SwiftUI

struct RootView: View {
    
    // 앱 최초 진입 상태 (onboarding 보여주기 여부 - 켜자마자 보여주어야 하니 true로 설정)
    @State private var showOnboarding: Bool = true
    
    var body: some View {
        
        ZStack {
            MainView(showOnboarding: $showOnboarding)
            
            if showOnboarding {
                OnboardingView {
                    showOnboarding = false
                }
            }
        }
        .onAppear {
            SoundManager.instance.playSound( // 앱 켜자마자 메인 화면 BGM 재생
                name: "MainBGM",
                ext: "mp3",
                loop: true
            )
        }
    }
}

#Preview {
    RootView()
}
