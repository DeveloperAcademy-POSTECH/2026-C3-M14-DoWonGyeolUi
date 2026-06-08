//
//  RootView.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//
//  앱 Flow 관리 파일

import SwiftUI

struct RootView: View {
    var body: some View {
        MainView()
        .onAppear {
            OrientationManager.supportedOrientations = .portrait
        
            SoundManager.instance.playSound(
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
