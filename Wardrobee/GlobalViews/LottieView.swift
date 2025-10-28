//
//  LottieView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 15/07/25.
//

import SwiftUI
import Lottie

struct LottieView: UIViewRepresentable {
    
    var animationFileName = "success"
    var loopMode: LottieLoopMode = .loop

    func makeUIView(context: Context) -> some UIView {
        let view = UIView()
        let animationView = LottieAnimationView(name: animationFileName)
        animationView.loopMode = .loop
        animationView.contentMode = .scaleAspectFill
        animationView.play()
        
        animationView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(animationView)
        
        NSLayoutConstraint.activate([
            animationView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            animationView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            animationView.widthAnchor.constraint(equalToConstant: 56),
            animationView.heightAnchor.constraint(equalToConstant: 56),
        ])
        return view
    }
    
    func updateUIView(_ uiView: UIViewType, context: Context) {
//        uiView.frame.origin = CGPoint(x: 10, y: 0)
//        uiView.frame.size = CGSize(width: 56, height: 56)
    }
}
