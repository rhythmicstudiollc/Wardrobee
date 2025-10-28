//
//  LoginView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 21/08/25.
//

import SwiftUI

struct LoginView: View {
    
    @Environment(\.dismiss) var dismiss
    @Binding var showBlur: Bool
    @State private var isAppleLoading = false
    @State private var isGoogleLoading = false
    @StateObject private var viewModel = LoginViewModel()
    var dismissAction: () -> Void
    var isFromWelcome = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.clear
                    .contentShape(Rectangle())
                    .ignoresSafeArea()
                    .onTapGesture {
                        dismiss()
                        self.showBlur = false
                    }
                bottomSheetView(geometry: geometry)
                
            }
            .background(TransparentBackground())
            .allowsHitTesting(!isAppleLoading || !isGoogleLoading)
        }
    }
    
    private func bottomSheetView(geometry: GeometryProxy) -> some View {
        VStack(spacing: 0){

            Capsule()
                .fill(Color.placeholderGray.opacity(0.2))
                .frame(width: 40, height: 5)
                .padding(.top, 14)
            
            HStack {
                Text("Login")
                    .fontModifier(font: .bold, size: 24, color: .black)
                Spacer()
                Button(action: {
                    dismiss()
                    self.showBlur = false
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.black)
                }
            }
            .padding(.top,16)
            socialButton
        }
        .padding(.horizontal,20)
        .padding(.bottom, geometry.safeAreaInsets.bottom == 0 ? 20 : geometry.safeAreaInsets.bottom + 20)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(8, corners: [.topLeft, .topRight])
        .frame(maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
    }
    
    private var socialButton: some View{
        VStack(spacing: 12){
            ButtonView(
                title: "Continue with Apple",
                backgroundColor: .black,
                borderColor: .white,
                textColor: .white,
                font: .medium,
                fontSize: 13,
                cornerRadius: 8,
                icon:"apple_icon",
                showIcon:true,
                isLoading: $isAppleLoading
            ) {
                AppleSignInCoordinator.shared.startSignIn { result in
                    switch result {
                    case .success(let user):
                        self.isAppleLoading = true
                        // Prepare AIStylistRequest with selected options
                        let selectedOptions: [SelectedOptionsRequest]
                        if let savedOptions = Utility.getSelectedOptions(),!savedOptions.isEmpty  {
                            selectedOptions = savedOptions
                        } else {
                            Utility.saveSelectedOptions(CacheObject.selectedOptionsRequest)
                            selectedOptions = CacheObject.selectedOptionsRequest
                        }
                        
                        let data = SocialLoginRequest(providerType: "apple",token: user.identityToken,email: user.email,fullName: "\(user.firstName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "") \(user.lastName ?? "")",isProfileCompleted: isFromWelcome == true ? nil : true,selectedOptions: selectedOptions.isEmpty == false ? selectedOptions : nil)
                        self.viewModel.socialLogin(parameters: data.toJSON()) {
                            self.isAppleLoading = false
                            dismissAction()
                            dismiss()
                            self.showBlur = false
                        } failure: {
                            self.isAppleLoading = false
                        }
                        print("✅ Apple login success: \(user)")
                    case .failure(let error):
                        self.isAppleLoading = false
                        print("❌ Apple login failed: \(error.localizedDescription)")
                    }
                }
            }
            
            ButtonView(
                title: "Continue with Google",
                backgroundColor: .black,
                borderColor: .white,
                textColor: .white,
                font: .medium,
                fontSize: 13,
                cornerRadius: 8,
                icon:"google_icon",
                showIcon:true,
                isLoading: $isGoogleLoading
            ) {
                GoogleSignInCoordinator.shared.startSignIn { result in
                    switch result {
                    case .success(let user):
                        self.isGoogleLoading = true
                        // Prepare AIStylistRequest with selected options
                        let selectedOptions: [SelectedOptionsRequest]
                        if let savedOptions = Utility.getSelectedOptions(),!savedOptions.isEmpty  {
                            selectedOptions = savedOptions
                        } else {
                            Utility.saveSelectedOptions(CacheObject.selectedOptionsRequest)
                            selectedOptions = CacheObject.selectedOptionsRequest
                        }
                        let data = SocialLoginRequest(providerType: "google",token: user.idToken,email: user.email,fullName: user.name?.trimmingCharacters(in: .whitespacesAndNewlines),isProfileCompleted: isFromWelcome == true ? nil : true,selectedOptions: selectedOptions.isEmpty == false ? selectedOptions : nil)
                        self.viewModel.socialLogin(parameters: data.toJSON()) {
                            self.isGoogleLoading = false
                            dismissAction()
                            dismiss()
                            self.showBlur = false
                        } failure: {
                            self.isGoogleLoading = false
                        }
                        print(result)
                        print("🌐 Google login success: \(user.name ?? "Unknown") | \(user.email ?? "")")
                    case .failure(let error):
                        print("🌐 Google login failed: \(error.localizedDescription)")
                    }
                }
            }
        }
        .padding(.top,30)
    }
}
