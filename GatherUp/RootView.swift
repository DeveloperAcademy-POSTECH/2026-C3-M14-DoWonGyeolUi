//
//  RootView.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//
//  앱 Flow 관리 파일



import SwiftUI

struct RootView: View {
    
    // 앱 최초 진입 상태 (onboarding 여부)
    @State private var showOnboarding: Bool = true

    var body: some View {
        Group {
            if showOnboarding {
                OnboardingView {
                    showOnboarding = false
                }
            } else {
                MainView()
                    .transition(.opacity)
            }
        }
        .onAppear {
            SoundManager.instance.playSound(
                name: "PowerUp",
                ext: "mp3",
                loop: true 
            )
        }
    }
}

#Preview {
    RootView()
}
