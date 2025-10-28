//
//  AccountSettingView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 26/08/25.
//

import SwiftUI

struct AccountSettingView: View {
    
    @Binding var path: NavigationPath
    
    var body: some View {
        VStack {
            //MARK: - Header
            headerView
            
            //MARK: - Settings
            settingRow(
                icon: .trashIcon,
                title: "Delete account",
                subtitle: "Manage account and app preferences",
                isHideBottomLine: true
            )
            .onTapGesture {
                self.path.append(Inspo.deleteAccountView.rawValue)
            }
            .padding(.top,12)
            .padding(.horizontal,20)
            Spacer()
        }
        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(true)
        .background(Color.background)
        .background(EnablePopGesture())
    }
    
    // MARK: - Header
    private var headerView: some View {
        HeaderView(isHidderProgessBar:true, isHeaderLabelShow: true, headerLabel: "Account setting") {
            path.removeLast()
        } cloneAction: {
            // Extra action if needed
        }
    }
    
    // MARK: - Setting Row
    private func settingRow(icon: ImageResource, title: String, subtitle: String?,isHideBottomLine:Bool = false) -> some View {
        VStack(spacing: 16) {
            HStack(spacing: 10) {
                Image(icon)
                    .scaledToFit()
                    .frame(width: 37,height: 37)
                    .background(.roseBrown.opacity(0.2))
                    .cornerRadius(4)
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .fontModifier(font: .medium, size: 14, color: .black)
                    if let subtitle = subtitle{
                        Text(subtitle)
                            .fontModifier(font: .regular, size: 12, color: .placeholderGray)
                    }
                }
                .padding(.vertical, 4)
                Spacer()
                Image(.directionRight)
            }
            if !isHideBottomLine{
                Rectangle()
                    .fill(Color.placeholderGray.opacity(0.1))
                    .frame(height: 1)
            }
        }
        .contentShape(Rectangle())
    }
}
