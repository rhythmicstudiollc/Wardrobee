//
//  SubscriptionView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 21/07/25.
//

import SwiftUI

struct SubscriptionView: View {
    
    var dismissAction: () -> Void
    @StateObject private var viewModel = SubscriptionViewModel()
    @State private var animate = false
    @State private var isLoading = false
    @State private var optionsAppear = false
    var isFromProfile:Bool = false
    @Binding var path: NavigationPath?
    @State private var featuresList:[FeaturesListRequest] = []
    @AppStorage(IS_FINISH_ONBOARDING) private var isFinishOnBoarding: Bool = false
    
    init(
        dismissAction: @escaping () -> Void,
        isFromProfile: Bool,
        path: Binding<NavigationPath>? = nil
    ) {
        self.dismissAction = dismissAction
        self.isFromProfile = isFromProfile
        if let path = path {
            // wrap Binding<NavigationPath> into Binding<NavigationPath?>
            self._path = Binding(
                get: { path.wrappedValue },
                set: { path.wrappedValue = $0 ?? NavigationPath() }
            )
        } else {
            // no path provided → use a constant nil binding
            self._path = .constant(nil)
        }
    }
    
    var body: some View {
        VStack(spacing: 0){
            //MARK: - Header
            headerView
            
            //MARK: - Title Subtitle
            titleSubtitleView
            
            //MARK: - PlanList
            planListView
            
            if isFromProfile{
                //MARK: - Features
                featureSection
            }
            Spacer()
            
            //MARK: - ButtonView
            buttonView
        }
        .padding(.top, 0)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .background(Color.background)
        .onAppear{
            featuresList = [FeaturesListRequest(icon: "visual_search", text: "Get instant results with smart visual search"),FeaturesListRequest(icon: "access_ai_stylist", text: "Discover exact or similar items — with direct links to shop"),FeaturesListRequest(icon: "save_time", text: "Save time, tabs, and headaches"),FeaturesListRequest(icon: "price_filter", text: "Match your budget with customizable price filters"),FeaturesListRequest(icon: "get_outfit", text: "Get outfit suggestions with your personal AI Stylist")]
            if isFromProfile{
                animate = true
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    withAnimation {
                        optionsAppear = true
                    }
                }
            }else{
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: {
                    animate = true
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        withAnimation {
                            optionsAppear = true
                        }
                    }
                })
            }
        }
        .allowsHitTesting(!self.viewModel.isLoading)
    }
    
    private var headerView: some View {
        HeaderView(
            isHiddenBackButton: !isFromProfile,
            isHidderProgessBar: true,
            isHidderCloseButton: isFromProfile,
            isHeaderLabelShow: true,
            headerLabel: "Subscription plan"
        ) {
            if isFromProfile {
                self.path?.removeLast()
            }
        } cloneAction: {
            if !isFromProfile {
                dismissAction()
            }
        }
    }
    
    private var titleSubtitleView: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Choose your plan")
                .fontModifier(font: .bold, size: 22, color: .black)

            Text("Join Wardrobee+ today and get exclusive, early access new feature. Change or cancel at anytime.")
                .fontModifier(font: .regular, size: 14, color: .black)
                .multilineTextAlignment(.leading)
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var planListView:some View{
        HStack(spacing: 10){
            ZStack{
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.roseBrown)
                    .padding(.top,7)
                VStack(spacing: 10){
                    Text("Monthly")
                        .fontModifier(font: .medium, size: 16, color: .white)

                    Text("$9.99/mo")
                        .fontModifier(font: .bold, size: 20, color: .white)
                        .multilineTextAlignment(.center)
                }
            }
            ZStack{
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.roseBrown.opacity(0.2), lineWidth: 1)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.roseBrown.opacity(0.1))
                    )
                    .padding(.top,7)
                VStack(spacing: 10){
                    Text("Yearly")
                        .fontModifier(font: .medium, size: 16, color: .black)

                    Text("$3.33/mo")
                        .fontModifier(font: .bold, size: 20, color: .black)
                        .multilineTextAlignment(.center)
                }
            }
            .overlay(alignment: .top){
                Text("Best value")
                    .fontModifier(font: .medium, size: 12, color: .white)
                    .foregroundColor(.white)
                    .padding(.vertical, 3)
                    .padding(.horizontal, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.black)
                    )
            }
        }
        .padding(.horizontal,24)
        .frame(height: 114)
        .padding(.top,17)
        .opacity(optionsAppear ? 1 : 0)
        .animation(.easeInOut(duration: 0.5), value: optionsAppear)
    }
    
    private var buttonView: some View {
        ButtonView(
            title: "Continue",
            backgroundColor: .black,
            borderColor: .white,
            textColor: .white,
            font: .medium,
            fontSize: 16,
            cornerRadius: 10,
            isLoading: $viewModel.isLoading
        ) {
            if isFromProfile{
                self.path?.removeLast()
            }else{
                if let userData = Utility.getUserData(){
                    if let isProfileCompleted = userData.isProfileCompleted{
                        if !isProfileCompleted{
                            var selectedOptions: [SelectedOptionsRequest] = []
                            if let savedOptions = Utility.getSelectedOptions(),!savedOptions.isEmpty {
                                selectedOptions = savedOptions
                            } else {
                                Utility.saveSelectedOptions(CacheObject.selectedOptionsRequest)
                                selectedOptions = CacheObject.selectedOptionsRequest
                            }
                            let data = UpdateUserRequest(isProfileCompleted: true,selectedOptions: selectedOptions)
                            self.viewModel.updateUser(parameters: data.toJSON()) {
                                isFinishOnBoarding = true
                                AppNavigator.setRoot(TabBarView())
                            } failure: {
                                isFinishOnBoarding = true
                                AppNavigator.setRoot(TabBarView())
                            }
                        }
                    }
                }else{
                    isFinishOnBoarding = true
                    AppNavigator.setRoot(TabBarView())
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 10)
        .opacity(animate ? 1 : 0)
        .animation(.easeOut(duration: 1.0), value: animate)
    }
    
    private var featureSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Features")
                .fontModifier(font: .bold, size: 18, color: .black)
                .opacity(optionsAppear ? 1 : 0)
            
            featureListView
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
        .padding(.top, 30)
    }
    
    private var featureListView: some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(Array(featuresList.enumerated()), id: \.element.text) { index, option in
                    FeaturesListView(emoji: option.icon ?? "", text: option.text ?? "",textColor: .black,imageTintColor: .black,imageBackgroundColor: .roseBrown.opacity(0.2))
                        .opacity(optionsAppear ? 1 : 0)
                        .offset(y: optionsAppear ? 0 : 20)
                        .animation(
                            .easeOut(duration: 0.5)
                                .delay(optionsAppear ? Double(index) * 0.1 : 0),
                            value: optionsAppear
                        )
                }
            }
        }
    }
}
