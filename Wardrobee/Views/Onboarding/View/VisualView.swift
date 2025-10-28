//
//  VisualView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 21/07/25.
//

import SwiftUI

struct VisualView: View {
    
    @Binding var path: NavigationPath
    @StateObject private var viewModel = ClothesQuestionViewModel()
    @State private var isLoading = false
    @State private var animate = false
    
    var body: some View {
        VStack(spacing: 0) {
            //MARK: - Header
            headerView
            Spacer()
            imageView
            VStack{
                titleSubtitleView
                buttonView
            }
            .background(.white)
        }
        .padding(.top, 0)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .background(Color.background)
        .onAppear{
            animate = true
        }
    }
    
    private var headerView: some View {
        HeaderView(isHidderProgessBar: true) {
            CacheObject.selectedOptionsRequest.removeLast()
            path.removeLast()
        } cloneAction: {
            
        }
    }
    
    private var imageView: some View {
        Image(.visualImageTwo)
            .scaledToFit()
            .aspectRatio(contentMode: .fit)
            .frame(maxWidth: .infinity)
            .overlay(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(1),
                        Color.white.opacity(0.6),
                        Color.white.opacity(0.0)
                    ]),
                    startPoint: .bottom,
                    endPoint: .top
                )
                .frame(height: 120),
                alignment: .bottom
            )
            .clipped()
    }

    
    private var titleSubtitleView: some View {
        VStack(alignment: .center, spacing: 10) {
            Text("Find It. Match It. Shop It.")
                .fontModifier(font: .bold, size: 22, color: .black)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            Text("Upload a screenshot. Wardrobee finds exact or similar items to shop instantly")
                .fontModifier(font: .regular, size: 14, color: .black)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
        .offset(y: animate ? 0 : -25)
        .opacity(animate ? 1 : 0)
        .animation(.easeOut(duration: 1.0), value: animate)
        .padding(.horizontal, 24)
        .padding(.bottom, 50)
        .padding(.top, 15)
    }
    
    private var buttonView: some View {
        ButtonView(
            title: "Next",
            backgroundColor: .black,
            borderColor: .white,
            textColor: .white,
            font: .medium,
            fontSize: 16,
            cornerRadius: 10,
            isLoading: $isLoading
        ) {
            print(CacheObject.selectedOptionsRequest.toJSON())
            path.append(OnBoardingFlow.visualTwoView.rawValue)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 10)
        .opacity(animate ? 1 : 0)
        .animation(.easeOut(duration: 1.0), value: animate)
    }
}
