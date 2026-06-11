//
//  SpectatorToastView.swift
//  GatherUp
//
//  Created by Erin Yaebin Kim on 6/10/26.
//

import SwiftUI

struct SpectatorToastView: View {
    var body: some View {
        Text("관전 중에는 조작할 수 없어요")
            .font(.custom("TmoneyRoundWind-ExtraBold", size: 36))
            .foregroundColor(.white)
            .padding(.horizontal, 26)
            .padding(.vertical, 14)
            .background(Color.black.opacity(0.25))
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
        SpectatorToastView()
    }
}
