//
//  HeaderView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 15/07/25.
//

import SwiftUI

struct HeaderView: View {
    
    var isHiddenBackButton:Bool = false
    var isHidderProgessBar:Bool = false
    var isHidderCloseButton:Bool = true
    var progress: Double = 0.0
    var closeButtonColor:Color = .black
    var isHeaderLabelShow:Bool = false
    var headerLabel:String? = nil
    var backAction: () -> Void
    var cloneAction: () -> Void
    var body: some View {
        HStack {
            backButton
            if !isHidderProgessBar{
                CustomProgressBar(value: progress)
                    .frame(maxWidth: .infinity)
                    .padding(.leading,80)
                    .padding(.trailing,80)
            }else{
                Spacer()
            }
            if isHeaderLabelShow{
                Text(headerLabel ?? "")
                    .fontModifier(font: .medium, size: 16, color: .black)
                    .frame(maxWidth: .infinity,alignment: .center)
            }
            closeButton
            
        }
        .padding(.horizontal, 24)
        .frame(height: 50)
        .frame(maxWidth: .infinity)
    }
    
    var backButton: some View{
        Button(action: {
            backAction()
        }) {
            Image(.directionLeftIcon)
                .resizable()
                .frame(width: 24, height: 24)
                .foregroundColor(.black)
        }
        .opacity(isHiddenBackButton ? 0 : 1)
    }
    
    var closeButton: some View{
        Button(action: {
            cloneAction()
        }) {
            Image(.remove)
                .resizable()
                .frame(width: 24, height: 24)
                .foregroundColor(closeButtonColor)
        }
        .opacity(isHidderCloseButton ? 0 : 1)
    }
}

struct CustomProgressBar: View {
    var value: Double
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .frame(height: 8)
                    .foregroundColor(.roseBrown.opacity(0.2))
                    .cornerRadius(4)

                Rectangle()
                    .frame(width: geometry.size.width * value, height: 8)
                    .foregroundColor(.roseBrown)
                    .cornerRadius(4)
            }
        }
        .frame(height: 8)
    }
}
