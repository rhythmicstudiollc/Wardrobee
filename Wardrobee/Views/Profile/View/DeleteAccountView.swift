//
//  DeleteAccountView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 26/08/25.
//

import SwiftUI

struct DeleteAccountView: View {
    
    @Binding var path: NavigationPath
    @State private var isLoading = false
    @State private var animate = false
    @State private var optionsAppear = false
    @State private var selectedOption: DeleteAccountReasonResponse?
    @StateObject private var viewModel = DeleteAccountViewModel()
    @State var otherReason:String = ""
    @AppStorage(IS_FINISH_ONBOARDING) private var isFinishOnBoarding: Bool = false
    
    var body: some View {
        VStack(spacing: 0) {
            //MARK: - Header
            headerView
            ScrollView {
                //MARK: - Title Subtitle
                titleSubtitleView
                
                //MARK: - Reason
                reasonSection
            }
            
            Spacer()
            
            //MARK: - Button
            buttonView
        }
        .toolbar(.hidden, for: .tabBar)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationBarBackButtonHidden(true)
        .background(Color.background)
        .background(EnablePopGesture())
        .onAppear{
            self.viewModel.deleteAccountReason {} failure: {}
            animate = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation {
                    optionsAppear = true
                }
            }
        }
        .allowsHitTesting(!isLoading)
    }
    
    // MARK: - Header
    private var headerView: some View {
        HeaderView(isHidderProgessBar:true, isHeaderLabelShow: true, headerLabel: "Delete account") {
            path.removeLast()
        } cloneAction: {
            // Extra action if needed
        }
    }
    
    private var titleSubtitleView: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("We’re sorry to see you leave 🥺")
                .fontModifier(font: .bold, size: 24, color: .black)
                .multilineTextAlignment(.leading)
            
            Text("Are you sure you want to delete your account?\nAll your data, including saved boards will be permanently removed.")
                .fontModifier(font: .regular, size: 14, color: .placeholderGray)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity,alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.top, 24)
    }
    
    private var reasonSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Reason for leaving")
                .fontModifier(font: .medium, size: 16, color: .black)
                .opacity(optionsAppear ? 1 : 0)
                .padding(.horizontal, 24)
            reasonListView
        }
        .padding(.top, 24)
        .frame(maxWidth: .infinity,alignment: .leading)
    }
    
    private var buttonView: some View {
        ButtonView(
            title: "Delete account",
            backgroundColor: .validation,
            borderColor: .white,
            textColor: .white,
            font: .medium,
            fontSize: 16,
            cornerRadius: 10,
            isLoading: $isLoading
        ) {
            self.isLoading = true
            let data = DeleteAccount(reason: self.selectedOption?.type == ReasonType.text.rawValue ? self.otherReason : self.selectedOption?.reason)
            self.viewModel.deleteAccount(parameters: data.toJSON()) {
                self.isLoading = false
                self.isFinishOnBoarding = false
                Utility.removeUserData()
                AppNavigator.setRoot(WelcomeView())
            } failure: {
                self.isLoading = false
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 10)
        .opacity(animate ? 1 : 0)
        .animation(.easeOut(duration: 1.0), value: animate)
        .disabled(self.selectedOption?.type == ReasonType.text.rawValue ? otherReason.isEmpty : self.selectedOption == nil)
    }
    
    private var reasonListView: some View {
        VStack(spacing: 0) {
            if let deleteAccountReasonResponse = CacheObject.deleteAccountReasonResponse{
                ForEach(Array(deleteAccountReasonResponse.enumerated()), id: \.element.id) { index, option in
                    reasonRow(option: option, index: index)
                }
            }
        }
    }
    
    private func reasonRow(option: DeleteAccountReasonResponse, index: Int) -> some View {
        ReasonOptionView(
            reason: option.reason ?? "",
            isSelected: selectedOption == option,
            isShowOtherReasonField: selectedOption?.type == ReasonType.text.rawValue && option.type == ReasonType.text.rawValue,
            isHideBottomLine: option.type == ReasonType.text.rawValue,
            otherReason: $otherReason
        )
        .opacity(optionsAppear ? 1 : 0)
        .offset(y: optionsAppear ? 0 : 20)
        .animation(
            .easeOut(duration: 0.5).delay(optionsAppear ? Double(index) * 0.1 : 0),
            value: optionsAppear
        )
        .onTapGesture {
            Utility.lightTouch()
            self.selectedOption = option
        }
    }
}
