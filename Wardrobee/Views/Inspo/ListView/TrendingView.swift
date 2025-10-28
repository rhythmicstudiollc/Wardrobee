//
//  TrendingView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 29/08/25.
//

import SwiftUI
import Kingfisher

struct TrendingView: View {
    var itemWidth: CGFloat
    var product: AIStylistProductResponse? // make optional
    
    var body: some View {
        VStack(spacing: 6) {
            // MARK: Image
            Group {
                if let thumbnail = product?.thumbnail, !thumbnail.isEmpty {
                    KFImage(URL(string: thumbnail))
                        .placeholder {
                            Image("product_placeholder")
                                .resizable()
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                                )
                                .redacted(reason: true ? .placeholder : [])
                        }
                        .fade(duration: 0.3)
                        .resizable()
                } else {
                    Image("product_placeholder")
                        .resizable()
                        .clipShape(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                        )
                }
            }
            
            // MARK: Title
            VStack(alignment: .leading, spacing: 5) {
                if let title = product?.title {
                    Text(title)
                        .fontModifier(font: .medium, size: 18, color: .black)
                        .lineLimit(1)
                } else {
                    Text("         ") // dummy text
                        .fontModifier(font: .medium, size: 18, color: .black)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // MARK: Price + Tag
            if let price = product?.price, !price.isEmpty || (product?.tag?.isEmpty == false) {
                HStack {
                    if let price = product?.price {
                        Text(price)
                            .fontModifier(font: .medium, size: 16, color: .init(hex: "#515967"))
                    }
                    
                    Spacer()
                    
                    if let tag = product?.tag {
                        Text(tag)
                            .fontModifier(font: .medium, size: 11, color: .white)
                            .padding(.vertical, 3)
                            .padding(.horizontal, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.black)
                            )
                    }
                }
            } else {
                // Dummy shimmer for price + tag
                HStack {
                    Text("   ")
                        .fontModifier(font: .medium, size: 16, color: .init(hex: "#515967"))
                    
                    Spacer()
                }
            }
        }
        .frame(width: itemWidth, height: itemWidth * 1.4)
        .frame(maxWidth: .infinity)
    }
}
