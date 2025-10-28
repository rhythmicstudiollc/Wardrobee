//
//  ShimmerHelper.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 24/09/25.
//
import SwiftUI

public struct ShimmerModifier: ViewModifier {
    let isActive: Bool
    let gradientColors: [Color]
    let backgroundColor: Color
    let cornerRadius: CGFloat
    
    public func body(content: Content) -> some View {
        ZStack {
            if isActive {
                // Background placeholder
                content
                    .background(backgroundColor)
                    .hidden()
                
                // Shimmer overlay
                TimelineView(.animation) { timeline in
                    let progress = timeline.date.timeIntervalSinceReferenceDate
                        .truncatingRemainder(dividingBy: 1.5) / 1.5
                    
                    LinearGradient(
                        gradient: Gradient(colors: gradientColors),
                        startPoint: UnitPoint(x: -0.3 + progress * 1.3,
                                              y: -0.3 + progress * 1.3),
                        endPoint: UnitPoint(x: 0 + progress * 1.3,
                                            y: 0 + progress * 1.3)
                    )
                    .mask(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    )
                }
            } else {
                content
            }
        }
        .drawingGroup()
    }
}

public extension View {
    /// Apply shimmer effect with optional custom colors and background
    func shimmer(
        isActive: Bool,
        gradientColors: [Color]? = nil,
        backgroundColor: Color? = nil,
        cornerRadius: CGFloat = 8
    ) -> some View {
        self.modifier(
            ShimmerModifier(
                isActive: isActive,
                gradientColors: gradientColors ?? [Color(hex: "#F4F4F4"), .white, Color(hex: "#F4F4F4")],
                backgroundColor: backgroundColor ?? Color(hex: "#F4F4F4"),
                cornerRadius: cornerRadius
            )
        )
    }
}
