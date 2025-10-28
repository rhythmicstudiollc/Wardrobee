//
//  SelectableOptionView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 15/07/25.
//

import SwiftUICore
import Kingfisher
import SwiftUI

struct OnboardingOption: View {
    let emoji: String
    let text: String
    let isSelected: Bool
    
    var body: some View {
        HStack {
            KFImage(URL(string: emoji))
                .placeholder {
                    ProgressView() // SwiftUI loader
                }
                .fade(duration: 0.3)
                .resizable()
                .frame(width: 22, height: 22)
            
            Text(text)
                .fontModifier(font: .medium, size: 16, color: .black)
            
            Spacer()
            
            Image(.tickIcon)
                .opacity(isSelected ? 1 : 0)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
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
