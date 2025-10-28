//
//  BodyShapeOptionView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 16/07/25.
//

import SwiftUI
import Kingfisher

struct BodyShapeOptionView: View {
    let shapeImage: String
    let text: String
    let isSelected: Bool
    
    var body: some View {
        ZStack {
            KFImage(URL(string: shapeImage))
                .placeholder {
                    ProgressView()
                }
                .fade(duration: 0.3)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
            VStack{
                Spacer()
                VStack(alignment: .leading) {
                    Text(text)
                        .fontModifier(font: .medium, size: 16, color: .black)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.black.opacity(0.4),
                            Color.black.opacity(0.0)
                        ]),
                        startPoint: .bottom,
                        endPoint: .top
                    )
                )
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.black.opacity(0.4), lineWidth: 0.2)
        )
        .overlay(alignment: .topTrailing) {
            Image(isSelected ? .tickIcon : .untickIcon)
                .padding(10)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .contentShape(Rectangle())
    }
}

