//
//  MonetizationView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 21/07/25.
//

import SwiftUI

struct MonetizationView: View {
    
    var dismissAction: () -> Void
    @StateObject private var viewModel = MonetizationViewModel()
    @State private var animate = false
    @State private var isLoading = false
    @State private var optionsAppear = false
    @State private var showSubscription = false
    @State private var offsetY: CGFloat = UIScreen.main.bounds.height
    @State private var featuresList:[FeaturesListRequest] = []
    @AppStorage(IS_FINISH_ONBOARDING) private var isFinishOnBoarding: Bool = false
    
    var body: some View {
        VStack(spacing: 0){
            //MARK: - Header
            headerView
            
            VStack(alignment: .leading,spacing: 10){
                //MARK: - Title
                titleView
                
                //MARK: - Sub Title
                subTitleView
            }
            .padding(.top,30)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(alignment: .leading,spacing: 12){
                Text("Features")
                    .fontModifier(font: .bold, size: 18, color: .white)
                    .opacity(optionsAppear ? 1 : 0)
                
                //MARK: - FeatureListView
                featureListView
            }
            .padding(.horizontal, 24)
            .padding(.bottom,12)
            .padding(.top,40)
            
            VStack(alignment: .center,spacing: 8){
                Text("Loved by thousands of style hunters")
                    .fontModifier(font: .black, size: 18, color: .white)
                    .multilineTextAlignment(.center)
                
                Text("Unlock unlimited scans & AI styling with Wardrobee+")
                    .fontModifier(font: .medium, size: 14, color: .white)
                    .multilineTextAlignment(.center)
            }
            .padding(.top,10)
            .padding(.horizontal, 24)
            .opacity(animate ? 1 : 0)
            .animation(.easeOut(duration: 1.0), value: animate)
            
            VStack(spacing: 0){
                Text("No commitment, cancel anytime")
                    .fontModifier(font: .medium, size: 14, color: .white)
                    .padding(.bottom, 20)
                    .padding(.horizontal, 24)
                    .multilineTextAlignment(.center)
                    .opacity(animate ? 1 : 0)
                    .animation(.easeOut(duration: 1.0), value: animate)
                
                //MARK: - ButtonView
                buttonView
            }
            .padding(.top,30)
        }
        .padding(.top, 0)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .background(Color.roseBrown)
        .onAppear{
            featuresList = [FeaturesListRequest(icon: "visual_search", text: "Get instant results with smart visual search"),FeaturesListRequest(icon: "access_ai_stylist", text: "Discover exact or similar items — with direct links to shop"),FeaturesListRequest(icon: "save_time", text: "Save time, tabs, and headaches"),FeaturesListRequest(icon: "price_filter", text: "Match your budget with customizable price filters"),FeaturesListRequest(icon: "get_outfit", text: "Get outfit suggestions with your personal AI Stylist")]
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: {
                animate = true
                withAnimation {
                    optionsAppear = true
                }
            })
        }
        .overlay(
            Group {
                if showSubscription {
                    SubscriptionView(
                        dismissAction: {
                            withAnimation(.easeInOut(duration: 0.4)) {
                                showSubscription = false
                            }
                        },
                        isFromProfile: false
                    )
                    .offset(y: offsetY)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            offsetY = 0
                        }
                    }
                    .onDisappear {
                        offsetY = UIScreen.main.bounds.height
                    }
                }
            }
        )
        .allowsHitTesting(!self.viewModel.isLoading)
    }
    
    
    private var headerView: some View {
        HeaderView(isHiddenBackButton: true,isHidderProgessBar: true,isHidderCloseButton: false,closeButtonColor:.white) {
        } cloneAction: {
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
    
    private var titleView: some View {
        Text("Stop wasting time hunting for outfits")
            .fontModifier(font: .black, size: 22, color: .white)
    }
    
    private var subTitleView: some View {
        Text("Wardrobee scans your screenshots and finds the exact pieces (or stylish dupes) in seconds.")
            .fontModifier(font: .medium, size: 14, color: .white)
    }
    
    private var featureListView: some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(Array(featuresList.enumerated()), id: \.element.text) { index, option in
                    FeaturesListView(emoji: option.icon ?? "", text: option.text ?? "")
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
    
    private var buttonView: some View {
        ButtonView(
            title: "Continue",
            backgroundColor: .black,
            borderColor: .white,
            textColor: .white,
            font: .medium,
            fontSize: 16,
            cornerRadius: 10,
            isLoading: $isLoading
        ) {
            self.showSubscription = true
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 10)
        .opacity(animate ? 1 : 0)
        .animation(.easeOut(duration: 1.0), value: animate)
    }
}
