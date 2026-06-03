//
//  thirdOnboardingView.swift
//  GatherUp
//
//  Created by Junbeom Kim on 5/29/26.
//

import SwiftUI

struct ThirdOnboardingView: View {
    
    var body: some View {
        
        ZStack {
            //
            VStack() {
                
                Text("SharePlay\n 시작 및 대기")
                    .font(Font.system(size: 24, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 48)
                    .padding(.bottom, 24)
                
                Text("게스트일 경우 전화를 연결 후\n Facetime 화면에 팝업이 뜨면\n [시작] 버튼을 눌러 접속해주세요")
                    .multilineTextAlignment(.center)
                
                Spacer()
                
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 224, height: 48)
                    .padding(.top, 48)
                    .padding(.bottom, 56)
                
                Spacer()
                
                Text("버튼을 누르면 앱이 자동으로 실행되며,\n 친구가 기다리고 있는 방으로 입장합니다")
                    .multilineTextAlignment(.center)
                    .padding(24)
                Text("이제 서로 소통하며 함께 게임을 즐겨보세요!")
                
                Spacer()
                
                Text("\("모여라!")가 설치되어있지 않다면 [설치] 버튼\n을 통해 앱스토어에서 다운로드를 받은 이후\n 다시 시도해주세요.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.gray)
                    .padding(24)
            }
            .frame(width: 344, height: 615)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color(white: 0.847))
                        
            )
        }
    }
}


#Preview {
    ThirdOnboardingView()
}


