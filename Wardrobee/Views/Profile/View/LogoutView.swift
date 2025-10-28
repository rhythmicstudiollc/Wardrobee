//
//  LogoutView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 26/08/25.
//

import SwiftUI

struct LogoutView: View {
    
    @Environment(\.dismiss) var dismiss
    @Binding var showBlur: Bool
    @StateObject private var viewModel = LogoutViewModel()
    @State private var isLoading = false
    @AppStorage(IS_FINISH_ONBOARDING) private var isFinishOnBoarding: Bool = false
    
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
        }
    }
    
    private func bottomSheetView(geometry: GeometryProxy) -> some View {
        VStack(spacing: 0){

            Capsule()
                .fill(Color.placeholderGray.opacity(0.2))
                .frame(width: 40, height: 5)
                .padding(.top, 14)
            
            VStack(alignment: .center){
                Text("Oh no! You’re leaving..\nAre you sure?")
                    .fontModifier(font: .bold, size: 24, color: .black)
                    .multilineTextAlignment(.center)
            }
            .padding(.top,30)
            actionButton
        }
        .padding(.horizontal,20)
        .padding(.bottom, geometry.safeAreaInsets.bottom == 0 ? 20 : geometry.safeAreaInsets.bottom + 20)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(8, corners: [.topLeft, .topRight])
        .frame(maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
    }
    
    private var actionButton: some View{
        HStack(spacing: 18){
            Button(action: {
                print("Cancel")
                dismiss()
                self.showBlur = false
            }) {
                Text("Cancel")
                    .fontModifier(font: .medium, size: 16, color: .black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical,17)
                    .background(Color.clear)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.black, lineWidth:  1)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.clear)
                            )
                    )
            }
            
            ButtonView(
                title: "Sign Out",
                backgroundColor: .roseBrown,
                borderColor: .white,
                textColor: .white,
                font: .medium,
                fontSize: 16,
                cornerRadius: 8,
                isLoading: $isLoading
            ) {
                self.isLoading = true
                let data = LogoutRequest(deviceId: DEVICE_UNIQUE_IDETIFICATION)
                self.viewModel.logout(parameters: data.toJSON()) {
                    self.isLoading = false
                    self.isFinishOnBoarding = false
                    Utility.removeUserData()
                    AppNavigator.setRoot(WelcomeView())
                } failure: {
                    self.isLoading = false
                }
            }
        }
        .padding(.top,50)
    }
}
