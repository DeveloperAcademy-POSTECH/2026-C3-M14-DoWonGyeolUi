//
//  LottieWrapper.swift
//  GatherUp
//
//  Created by 채유성 on 6/10/26.
//

import SwiftUI
import Lottie

struct LottieView: UIViewRepresentable {
    let animationName: String
    let loopMode: LottieLoopMode = .loop
    
    func makeUIView(context: Context) -> LottieAnimationView {
        let view = LottieAnimationView(name: animationName)

        view.loopMode = loopMode
        view.contentMode = .scaleAspectFit

        view.play()

        return view
    }

    func updateUIView(_ uiView: LottieAnimationView, context: Context) {}
}
