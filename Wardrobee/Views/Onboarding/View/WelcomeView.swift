//
//  WelcomeView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 15/07/25.
//

import SwiftUI

struct WelcomeView: View {
    
    @State private var isLoading = false
    @State private var path = NavigationPath()
    @State private var animate = false
    @State private var showBlur = false
    @State private var showLoginSheet = false
    
    
    var body: some View {
        NavigationStack(path: $path) {
            ZStack{
                VStack(spacing: 0) {
                    //MARK: - Header
                    headerView
                    
                    //MARK: - Image
                    welcomeImage
                    Spacer()
                    
                    //MARK: - Button
                    loginButton
                    buttonView
                }
                .padding(.top, 88)
                .background(Color.background)
                .navigationDestination(for: String.self) { screen in
                    switch screen {
                    case OnBoardingFlow.clothesQuestionView.rawValue:
                        ClothesQuestionView(path: $path)
                    case OnBoardingFlow.lookingRightItemQuestionView.rawValue:
                        LookingRightItemQuestionView(path: $path)
                    case OnBoardingFlow.spendOnClothesQuestionView.rawValue:
                        SpendOnClothesQuestionView(path: $path)
                    case OnBoardingFlow.outfitInspirationQuestionView.rawValue:
                        OutfitInspirationQuestionView(path: $path)
                    case OnBoardingFlow.shoppingOnlineQuestionView.rawValue:
                        ShoppingOnlineQuestionView(path: $path)
                    case OnBoardingFlow.genderQuestionView.rawValue:
                        GenderQuestionView(path: $path)
                    case OnBoardingFlow.ageQuestionView.rawValue:
                        AgeQuestionView(path: $path)
                    case OnBoardingFlow.representsYourCurrentStyleQuestionView.rawValue:
                        RepresentsYourCurrentStyleQuestionView(path: $path)
                    case OnBoardingFlow.styleDrawnToQuestionView.rawValue:
                        StyleDrawnToQuestionView(path: $path)
                    case OnBoardingFlow.bodyShapeQuestionView.rawValue:
                        BodyShapeQuestionView(path: $path)
                    case OnBoardingFlow.visualView.rawValue:
                        VisualView(path: $path)
                    case OnBoardingFlow.visualTwoView.rawValue:
                        VisualTwoView(path: $path)
                    case OnBoardingFlow.analyzingView.rawValue:
                        AnalyzingView(path: $path)
                    default:
                        EmptyView()
                    }
                }
                .fullScreenCover(isPresented: $showLoginSheet) {
                    LoginView(showBlur: $showBlur,dismissAction: {
                        if let userData = Utility.getUserData(){
                            if let isProfileCompleted = userData.isProfileCompleted{
                                if isProfileCompleted{
                                    AppNavigator.setRoot(TabBarView())
                                }else{
                                    path.append(OnBoardingFlow.clothesQuestionView.rawValue)
                                }
                            }else{
                                path.append(OnBoardingFlow.clothesQuestionView.rawValue)
                            }
                        }
                    }, isFromWelcome: true)
                }
                .onAppear{
                    UINavigationBar.setAnimationsEnabled(true)
                }
                if showBlur {
                    CustomBlurView(color: .black, alpha: 0.3, radius: 3)
                        .ignoresSafeArea()
                }
            }
        }
    }
    
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 6) {
            (
                Text("Welcome to ")
                    .foregroundColor(.black)
                +
                
                Text("Wardrobee!")
                    .foregroundColor(.roseBrown)
            )
            .font(.custom(FontTypes.black.fontName, size: 28))
            Text("Your shortcut to effortless style.")
                .fontModifier(font: .regular, size: 18, color: .black)
        }
        .offset(y: animate ? 0 : -25)
        .opacity(animate ? 1 : 0)
        .animation(.easeOut(duration: 1.0), value: animate)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .onAppear {
            animate = true
        }
    }
    
    private var loginButton:some View{
        VStack(alignment: .center,spacing: 0){
            HStack(spacing: 5){
                Text("Already have an account?")
                    .fontModifier(font: .regular, size: 14, color: .black)
                Button {
                    showLoginSheet = true
                    withAnimation { showBlur = true }
                } label: {
                    Text("LogIn")
                        .fontModifier(font: .bold, size: 14, color: .black)
                        .underline(true, color: .black)
                }

            }
        }
        .padding(.vertical,20)
    }
    
    private var buttonView: some View {
        ButtonView(
            title: "Let’s get started",
            backgroundColor: .black,
            borderColor: .white,
            textColor: .white,
            font: .medium,
            fontSize: 16,
            cornerRadius: 10,
            isLoading: $isLoading
        ) {
            path.append(OnBoardingFlow.clothesQuestionView.rawValue)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 10)
        .opacity(animate ? 1 : 0)
        .animation(.easeOut(duration: 1.0), value: animate)
    }
    
    private var welcomeImage: some View {
        Image("welcome_image")
            .resizable()
            .padding(.vertical,22)
            .opacity(animate ? 1 : 0)
            .animation(.easeOut(duration: 1.0), value: animate)
    }
}

#Preview {
    WelcomeView()
}
