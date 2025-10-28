//
//  FontModifier.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 15/07/25.
//

import SwiftUI

extension View {
    func fontModifier(font: FontTypes = .regular, size: CGFloat, color: Color = .primary) -> some View {
        self
            .font(.custom(font.fontName, size: size))
            .foregroundColor(color)
    }
}

enum FontTypes {
    case regular, medium, light, bold, semiBold, black

    var fontName: String {
        switch self {
        case .regular: return "Satoshi-Regular"
        case .medium: return "Satoshi-Medium"
        case .light: return "Satoshi-Light"
        case .bold: return "Satoshi-Bold"
        case .semiBold: return "Satoshi-SemiBold"
        case .black: return "Satoshi-Black"
        }
    }
}
