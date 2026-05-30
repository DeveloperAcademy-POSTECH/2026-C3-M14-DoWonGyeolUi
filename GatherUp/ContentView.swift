//
//  ContentView.swift
//  GatherUp
//
//  Created by 채유성 on 5/28/26.
//

import SwiftUI

struct ContentView: View {
    @State var showOnboarding: Bool = true
    
    var body: some View {
        
        ZStack {
            VStack {
                
                Text("메인 페이지")
            }
            .padding()
            
            if showOnboarding {
                Color.gray.opacity(0.25)
                    .ignoresSafeArea(edges: .all)
                //온보딩플로우 진행 시 뒷배경 음영처리
                OnboardingView(onboardingComplete: { showOnboarding = false})
                // onboardingComplete는 () -> Void 타입의 클로저를 담는 상수.
                // 부모뷰(ContentView)가 OnboardingView 생성 시 완료 후 실행할 동작을 넘김.
                // 온보딩 중 isCompleted가 true일 때 onboardingComplete()를 호출.
                // 여기서 넘긴 showOnboarding = false가 실행됨.
            }
            
        }
    }
}

#Preview {
    ContentView()
}
