//
//  SpectatorEntryModalView.swift
//  GatherUp
//
//  Created by Erin Yaebin Kim on 6/10/26.
//

import SwiftUI

struct SpectatorEntryModalView: View {
    let onEnterAsSpectator: () -> Void
    
    var body: some View {
        VStack(spacing: 24){
            VStack(spacing: 16){
                Text("플레이어 자리가 모두 찼어요")
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 24))
                    .foregroundColor(Color("orange_09"))
                    .multilineTextAlignment(.center)
                    .kerning(-1.2)
                    .lineSpacing(-2.0)
                
                Text("관전자로만 입장할 수 있어요.\n 플레이는 할 수 없지만,\n친구들의 게임을 함께 지켜볼 수 있어요.")
                    .font(.custom("TmoneyRoundWind-Regular", size: 16))
                    .foregroundColor(Color("orange_08"))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2.0)
            }
            Button(action:{onEnterAsSpectator()
            }){
                Text("관전자로 입장하기")
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                    .foregroundColor(Color("sand_01"))
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                    //.frame(width: 180, height: 48)
                    .background(Color("orange_05"))
                    .cornerRadius(8)
            }
        }
        .padding(.top, 32)
        .padding(.bottom, 24)
        .padding(.horizontal, 56)
        .background(Color("gray_01"))
        .clipShape(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
    }
}

#Preview(traits: .landscapeRight) {
    ZStack {
            Color("sand_02")
                .ignoresSafeArea()
            
            Color.black
                .opacity(0.45)
                .ignoresSafeArea()
            
            SpectatorEntryModalView {
                print("관전자로 입장")
            }
        }
}
