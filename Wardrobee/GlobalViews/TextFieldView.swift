//
//  TextFieldView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 16/07/25.
//

import SwiftUI

struct TextFieldView: View {
    // MARK: - Config
    var placeholder: String = "Placeholder"
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var height: CGFloat = 60
    var limit: Int? = nil
    var editingColor: Color = Color.roseBrown
    var normalColor: Color = Color.roseBrown.opacity(0.3)
    var textColor: Color = .black
    var fontTypes: FontTypes = .medium
    var fontSize:CGFloat = 16
    
    // MARK: - Local state
    @State private var isEditing: Bool = false
    
    var body: some View {
        ZStack {
            // Background + Border
            RoundedRectangle(cornerRadius: 8)
                .stroke(isEditing ? editingColor : normalColor, lineWidth: isEditing ? 2 : 1)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white)
                )
            
            HStack(spacing: 8) {
                TextField(
                    "",
                    text: $text,
                    onEditingChanged: { isEditing = $0 }
                )
                .onChange(of: text) { newValue in
                    if let limit = limit, text.count > limit {
                        text = String(text.prefix(limit))
                    }
                }
                .keyboardType(keyboardType)
                .fontModifier(font: fontTypes, size: fontSize, color: textColor)
                .padding(.horizontal, 18)
                .textFieldStyle(.plain)
                .tint(.roseBrown)
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .placeholder(when: text.isEmpty) {
                    Text(placeholder)
                        .fontModifier(font: fontTypes, size: fontSize, color: Color.placeholderGray)
                        .padding(.horizontal, 18)
                }
            }
        }
        .frame(height: height)
    }
}

#Preview {
    TextFieldView(text: .constant(""))
        .previewLayout(.sizeThatFits)
        .padding()
        .background(Color.red.opacity(0.4))
}

extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {
        
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}
