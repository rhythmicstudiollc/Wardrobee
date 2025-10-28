//
//  ReasonOptionView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 26/08/25.
//

import SwiftUI

struct ReasonOptionView: View {
    let reason: String
    let isSelected: Bool
    let isShowOtherReasonField:Bool
    var isHideBottomLine:Bool = false
    @Binding var otherReason:String
    
    var body: some View {
        VStack(spacing: 0){
            HStack(spacing: 8){
                Image(isSelected ? .tickIcon : .untickTwoIcon)
                    .resizable()
                    .frame(width: 20,height: 20)
                Text(reason)
                    .fontModifier(font: .medium, size: 14, color: .black)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 16)
            if isShowOtherReasonField{
                otherReasonTextFieldView
            }
            if !isHideBottomLine{
                Rectangle()
                    .fill(Color.placeholderGray.opacity(0.1))
                    .frame(height: 1)
            }
        }
        .padding(.horizontal,24)
        .contentShape(Rectangle())
    }
    
    //MARK:- UITextField
    private var otherReasonTextFieldView: some View {
        TextFieldView(
            placeholder: "Write a reason...",
            text: $otherReason,
            keyboardType: .default,
            fontTypes: .regular
        )
    }
}
