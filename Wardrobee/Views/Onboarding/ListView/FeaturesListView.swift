//
//  FeaturesListView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 21/07/25.
//

import SwiftUI

struct FeaturesListView: View {
    
    let emoji: String
    let text: String
    var textColor:Color = .white
    var imageTintColor:Color = .white
    var imageBackgroundColor:Color = .white.opacity(0.2)
    
    var body: some View {
        HStack(spacing: 8){
            Image(emoji)
                .renderingMode(.template)
                .foregroundColor(imageTintColor)
                .scaledToFit()
                .frame(width: 30,height: 30)
                .background(imageBackgroundColor)
                .cornerRadius(4)

            Text(text)
                .fontModifier(font: .medium, size: 16, color: textColor)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
