//
//  ActivityIndicatorView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 15/07/25.
//

import Foundation
import UIKit
import SwiftUI

struct ActivityIndicatorView: UIViewRepresentable {

    @Binding var isAnimating: Bool

    func makeUIView(context: UIViewRepresentableContext<ActivityIndicatorView>) -> UIActivityIndicatorView {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
        indicator.hidesWhenStopped = true
        return indicator
    }

    func updateUIView(_ uiView: UIActivityIndicatorView, context: UIViewRepresentableContext<ActivityIndicatorView>) {
        if isAnimating{
            uiView.isHidden = false
            uiView.startAnimating()
        }else{
            uiView.isHidden = true
            uiView.stopAnimating()
        }
    }
}
