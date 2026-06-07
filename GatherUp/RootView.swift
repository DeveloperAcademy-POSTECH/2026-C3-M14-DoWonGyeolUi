//
//  RootView.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//
//  앱 Flow 관리 파일
//  키위 등장



import SwiftUI

struct RootView: View {
    // 앱 최초 진입 상태 (onboarding 여부)
    @State private var showOnboarding: Bool = true
    
    var body: some View {
        
        // 뒤 화면이 비치지 않도록 하기 위함
        if showOnboarding {
            OnboardingView {
                    showOnboarding = false
            }
        } else {
            MainView()
                .transition(.opacity) // 부드러운 전환
        }
    }
}

#Preview {
    RootView()
}
