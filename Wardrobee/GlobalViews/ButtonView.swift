//
//  ButtonView.swift
//  Wardrobee
//
//  Created by Hardik Gajear on 15/07/25.
//
import SwiftUI

struct ButtonView: View {
    var title: String = ""
    var height: CGFloat = 56
    var backgroundColor: Color = .black
    var borderColor: Color = .white
    var textColor: Color = .white
    var font: FontTypes = .medium
    var fontSize: CGFloat = 16
    var cornerRadius: CGFloat? = 8
    var enable: Bool = true
    var icon: String? = nil
    var showIcon: Bool = true
    
    @Binding var isLoading: Bool
    var action: () -> Void

    var body: some View {
        Button(action: {
            if !isLoading {
                Utility.heavyTouch()
                action()
            }
        }) {
            ZStack {
                // Background
                if let cornerRadius = cornerRadius {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(backgroundColor)
                } else {
                    Capsule()
                        .fill(backgroundColor)
                }

                // Content OR Loader
                if isLoading {
                    LottieView(animationFileName: "loader", loopMode: .loop)
                        .frame(width: 40, height: 40)
                } else {
                    HStack(spacing: 8) {
                        if let icon = icon, showIcon {
                            Image(icon)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 20, height: 20)
                        }
                        
                        Text(title)
                            .fontModifier(font: font, size: fontSize, color: textColor)
                    }
                    .padding(.horizontal, 12)
                }
            }
            .frame(height: height)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

struct BorderLoadingAnimation: ViewModifier {
    @Binding var isAnimating: Bool
    var cornerRadius: CGFloat?

    @State private var rotation: Double = 0
    private let lineWidth: CGFloat = 3

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    if isAnimating {
                        if let cornerRadius = cornerRadius {
                            RoundedRectangle(cornerRadius: cornerRadius)
                                .strokeBorder(
                                    AngularGradient(
                                        stops: [
                                            .init(color: .black, location: 0),
                                            .init(color: .roseBrown, location: 0.1),
                                            .init(color: .roseBrown, location: 0.4),
                                            .init(color: .black, location: 0.5)
                                        ],
                                        center: .center,
                                        angle: .degrees(rotation)
                                    ),
                                    lineWidth: lineWidth
                                )
                                .frame(width: geometry.size.width, height: geometry.size.height)
                        } else {
                            Capsule()
                                .strokeBorder(
                                    AngularGradient(
                                        stops: [
                                            .init(color: .black, location: 0),
                                            .init(color: .roseBrown, location: 0.1),
                                            .init(color: .roseBrown, location: 0.4),
                                            .init(color: .black, location: 0.5)
                                        ],
                                        center: .center,
                                        angle: .degrees(rotation)
                                    ),
                                    lineWidth: lineWidth
                                )
                                .frame(width: geometry.size.width, height: geometry.size.height)
                        }
                    }
                }
            )
            .onAppear {
                if isAnimating { startRotation() }
            }
            .onChange(of: isAnimating) { newValue in
                if newValue { startRotation() }
            }
    }

    private func startRotation() {
        rotation = 0
        withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
            rotation = 360
        }
    }
}

extension View {
    func borderLoadingAnimation(isAnimating: Binding<Bool>, cornerRadius: CGFloat? = 8) -> some View {
        self.modifier(BorderLoadingAnimation(isAnimating: isAnimating, cornerRadius: cornerRadius))
    }
}
