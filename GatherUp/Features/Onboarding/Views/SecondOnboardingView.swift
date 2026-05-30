//
//  secondOnboardingView.swift
//  GatherUp
//
//  Created by Junbeom Kim on 5/29/26.
//

import SwiftUI

struct SecondOnboardingView: View {
    
    var body: some View {
        
        ZStack {
            //
            VStack() {
                
                Text("함께할 친구\n 초대하기")
                    .font(Font.system(size: 24, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .padding(.top, 48)
                    .padding(.bottom, 24)
                
                Text("연락처를 통해 게임에 초대할\n 친구를 선택해 주세요")
                    .multilineTextAlignment(.center)
                
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 224, height: 164)
                    .padding(.top, 48)
                    .padding(.bottom, 56)
                
                Spacer()
                
                Text("모두 선택했다면 [FaceTime] 버튼을\n 눌러 FaceTime을 시작해 주세요")
                    .multilineTextAlignment(.center)
                
                Spacer()
            }
            .frame(width: 344, height: 615)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color(white: 0.847))
                        
            )
        }
    }
}


#Preview {
    SecondOnboardingView()
}


