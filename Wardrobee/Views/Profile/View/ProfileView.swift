//
//  ProfileView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 25/08/25.
//

import SwiftUI
import Kingfisher

struct ProfileView: View {
    
    @Binding var path: NavigationPath
    @Binding var showBlur: Bool
    @State private var showLogoutSheet = false
    @StateObject private var viewModel = ProfileViewModel()
        
    var body: some View {
        GeometryReader { geometry in
            VStack {
                //MARK: - Header
                headerView
                
                //MARK: - Profile
                profileView(geometry: geometry)
                
                //MARK: - Settings (Scrollable)
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        settingRow(
                            icon: .editProfileIcon,
                            title: "Edit Profile",
                            subtitle: "Update your personal info"
                        )
                        .onTapGesture {
                            self.path.append(Inspo.editProfileView.rawValue)
                        }
                        
                        settingRow(
                            icon: .settingIcon,
                            title: "Account & App setting",
                            subtitle: "Manage account and app preferences"
                        )
                        .onTapGesture {
                            self.path.append(Inspo.accountSettingView.rawValue)
                        }
                        
                        settingRow(
                            icon: .crownIcon,
                            title: "Subscription Plan",
                            subtitle: "Subscribe and manage plan "
                        )
                        .onTapGesture {
                            self.path.append(Inspo.subscriptionView.rawValue)
                        }
                        
                        settingRow(
                            icon: .logoutIcon,
                            title: "Sign out",
                            subtitle: nil,
                            isHideBottomLine: true
                        )
                        .onTapGesture {
                            showLogoutSheet = true
                            withAnimation { showBlur = true }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.vertical,30)
            }
            .toolbar(.hidden, for: .tabBar)
            .navigationBarBackButtonHidden(true)
            .background(Color.background)
            .background(EnablePopGesture())
            .fullScreenCover(isPresented: $showLogoutSheet) {
                LogoutView(showBlur: $showBlur)
            }
            .onAppear{
                viewModel.fetchData()
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HeaderView(isHidderProgessBar:true, isHeaderLabelShow: true, headerLabel: "My Profile") {
            path.removeLast()
        } cloneAction: {
            // Extra action if needed
        }
    }
    
    // MARK: - Profile
    private func profileView(geometry: GeometryProxy) -> some View {
        let safeWidth = max(geometry.size.width, 0)
        let imageSize = safeWidth * 0.2
        
        return VStack(spacing: 10) {
            Group {
                if let profilePic = viewModel.user?.profilePic,
                   let url = URL(string: profilePic) {
                    KFImage(url)
                        .placeholder {
                            ZStack {
                                Image("profile_placeholder")
                                    .resizable()
                                    .scaledToFill()
                                
                                ProgressView()
                                    .tint(.roseBrown)
                            }
                            .frame(width: imageSize, height: imageSize)
                            .clipShape(Circle())
                        }
                        .resizable()
                } else {
                    Image("profile_placeholder")
                        .resizable()
                }
            }
            .scaledToFill()
            .frame(width: imageSize, height: imageSize)
            .clipShape(Circle())
            
            let fullName = viewModel.user?.fullName?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true ? "Anonymous" : viewModel.user?.fullName
            Text(fullName ?? "Anonymous")
                .fontModifier(font: .bold, size: 20, color: .black)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 40)
    }
    
    // MARK: - Reusable Setting Row
    private func settingRow(icon: SwiftUI.ImageResource, title: String, subtitle: String?,isHideBottomLine:Bool = false) -> some View {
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
