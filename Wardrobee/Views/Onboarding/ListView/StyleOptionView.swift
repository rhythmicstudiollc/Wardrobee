//
//  StyleOptionView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 16/07/25.
//

import SwiftUI

struct StyleOptionView: View {
    let title: String
    let subTitle: String
    let isSelected: Bool
    
    var body: some View {
        HStack{
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .fontModifier(font: .bold, size: 16, color: .black)
                Text(subTitle)
                    .fontModifier(font: .medium, size: 14, color: .placeholderGray)
            }
            Spacer()
            Image(.tickIcon)
                .opacity(isSelected ? 1 : 0)
        }
        .padding(.vertical, 10)
        .padding(.leading, 10)
        .padding(.trailing, 18)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isSelected ? Color.roseBrown : Color.roseBrown.opacity(0.3), lineWidth: isSelected ? 2 : 1)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white)
                )
        )
    }
}
