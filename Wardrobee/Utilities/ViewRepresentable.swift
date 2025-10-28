//
//  ViewRepresentable.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 21/08/25.
//

import SwiftUI
import VisualEffectView

// Helper to remove UIKit background
struct TransparentBackground: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        DispatchQueue.main.async {
            view.superview?.superview?.backgroundColor = .clear
        }
        return view
    }
    func updateUIView(_ uiView: UIView, context: Context) {}
}

// Custom shape that only rounds specific corners
struct RoundedCorner: Shape {
    var radius: CGFloat = 20
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct CustomBlurView: UIViewRepresentable {
    var color: UIColor
    var alpha: CGFloat
    var radius: CGFloat

    func makeUIView(context: Context) -> VisualEffectView {
        let blur = VisualEffectView()
        blur.colorTint = color
        blur.colorTintAlpha = alpha
        blur.blurRadius = radius
        blur.scale = 1
        return blur
    }

    func updateUIView(_ uiView: VisualEffectView, context: Context) {
        uiView.colorTint = color
        uiView.colorTintAlpha = alpha
        uiView.blurRadius = radius
    }
}

struct EnablePopGesture: UIViewControllerRepresentable {
   
    func makeUIViewController(context: Context) -> UIViewController {
        LifecycleController()
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
    
    class LifecycleController: UIViewController {
        var navigation:UINavigationController? = nil
        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            self.navigation = navigationController
            if let gesture = navigationController?.interactivePopGestureRecognizer {
                gesture.isEnabled = true
                gesture.delegate = nil
            }
        }
        
        override func viewDidDisappear(_ animated: Bool) {
            super.viewDidDisappear(animated)
            if let gesture = self.navigation?.interactivePopGestureRecognizer {
                gesture.isEnabled = false
                gesture.delegate = BlockPopGestureDelegate.shared
                self.navigation = nil
            }
        }
    }
}

/// Blocker singleton so it doesn’t get deallocated
class BlockPopGestureDelegate: NSObject, UIGestureRecognizerDelegate {
    static let shared = BlockPopGestureDelegate()
    
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return false
    }
}
