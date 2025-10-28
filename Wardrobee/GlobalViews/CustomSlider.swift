//
//  CustomSlider.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 29/08/25.
//

import SwiftUI

struct CustomSlider: View {
    @Binding var value: Double
    var range: ClosedRange<Double> = 0...20
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.init(hex: "#EAEAEA"))
                    .frame(height: 7)
                
                Capsule()
                    .fill(Color.roseBrown)
                    .frame(width: CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound)) * geo.size.width, height: 7)
                
                Circle()
                    .fill(Color.roseBrown)
                    .frame(width: 15, height: 15)
                    .offset(x: CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound)) * geo.size.width - 12)
                    .gesture(
                        DragGesture().onChanged { gesture in
                            let ratio = min(max(0, gesture.location.x / geo.size.width), 1)
                            value = range.lowerBound + Double(ratio) * (range.upperBound - range.lowerBound)
                        }
                    )
            }
        }
        .frame(height: 15)
    }
}


struct CustomRangeSlider: View {
    @Binding var lowerValue: Double
    @Binding var upperValue: Double
    
    var range: ClosedRange<Double> = 0...300
    private let thumbSize: CGFloat = 20
    private let trackHeight: CGFloat = 5
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Base Track
                Capsule()
                    .fill(Color(hex: "#EAEAEA"))
                    .frame(height: trackHeight)
                
                // Selected Range Track
                Capsule()
                    .fill(Color.roseBrown)
                    .frame(
                        width: CGFloat((upperValue - lowerValue) / (range.upperBound - range.lowerBound)) * geo.size.width,
                        height: trackHeight
                    )
                    .offset(x: position(for: lowerValue, in: geo.size.width))
                
                // Lower Thumb
                Circle()
                    .fill(Color.roseBrown)
                    .frame(width: thumbSize, height: thumbSize)
                    .offset(
                        x: thumbX(for: lowerValue, upper: upperValue, in: geo.size.width, isLower: true)
                    )
                    .gesture(
                        DragGesture()
                            .onChanged { gesture in
                                let ratio = min(max(0, gesture.location.x / geo.size.width), 1)
                                let newValue = range.lowerBound + Double(ratio) * (range.upperBound - range.lowerBound)
                                lowerValue = min(newValue, upperValue)
                            }
                    )
                
                // Upper Thumb
                Circle()
                    .fill(Color.roseBrown)
                    .frame(width: thumbSize, height: thumbSize)
                    .offset(
                        x: thumbX(for: upperValue, upper: lowerValue, in: geo.size.width, isLower: false)
                    )
                    .gesture(
                        DragGesture()
                            .onChanged { gesture in
                                let ratio = min(max(0, gesture.location.x / geo.size.width), 1)
                                let newValue = range.lowerBound + Double(ratio) * (range.upperBound - range.lowerBound)
                                upperValue = max(newValue, lowerValue)
                            }
                    )
            }
        }
        .frame(height: 35)
    }
    
    // MARK: - Helpers
    
    private func position(for value: Double, in width: CGFloat) -> CGFloat {
        CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound)) * width
    }
    
    private func thumbX(for value: Double, upper: Double, in width: CGFloat, isLower: Bool) -> CGFloat {
        var x = position(for: value, in: width) - thumbSize / 2
        // Add slight offset when both thumbs overlap
        if abs(upper - lowerValue) < 1 {
            x += isLower ? -4 : 4
        }
        return x
    }
}
