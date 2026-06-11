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
        
        view.transform = CGAffineTransform(scaleX: 0.4, y: 0.4)
        view.alpha = 0
        
        view.play()
        return view
    }
    
    func updateUIView(_ uiView: LottieAnimationView, context: Context) {
        DispatchQueue.main.async {
            UIView.animate(withDuration: 0.6,
                           delay: 0,
                           usingSpringWithDamping: 0.75,
                           initialSpringVelocity: 0.6,
                           options: []) {
                uiView.transform = .identity
                uiView.alpha = 1
            }
        }
    }
}
