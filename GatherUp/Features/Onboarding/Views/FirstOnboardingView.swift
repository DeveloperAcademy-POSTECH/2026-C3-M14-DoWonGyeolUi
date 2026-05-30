//
//  firstOnboardingView.swift
//  GatherUp
//
//  Created by Junbeom Kim on 5/29/26.
//

import SwiftUI

struct FirstOnboardingView: View {
    var body: some View {
        
        ZStack {
            //
            VStack(spacing: 24) {
                
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 224, height: 164)
                    .padding(.top, 48)
                    .padding(.bottom, 56)
                
                
                Text("SharePlay\n 시작하기")
                    .font(Font.system(size: 24, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                
                Text("메인 페이지 하단에서\n SharePlay 버튼을 눌러주세요")
                    .multilineTextAlignment(.center)
                
                Spacer()
                
                Text("sharPlay 임시")
                    .background(RoundedRectangle(cornerRadius: 16)
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 156, height: 46))
                Spacer()
            }
            .frame(width: 344, height: 615)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color(white: 0.847))
                        
            )
        }
    }
}


#Preview {
    FirstOnboardingView()
}
