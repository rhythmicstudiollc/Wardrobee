//
//  ClothesQuestionView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 15/07/25.
//

import SwiftUI


struct ClothesQuestionView: View {
    
    @Binding var path: NavigationPath
    @StateObject private var viewModel = ClothesQuestionViewModel()
    @State private var isLoading = false
    @State private var animate = true
    @State private var progress = 0.0
    @State private var selectedOption: OptionsResponse?
    @State private var optionsAppear = false
    
    init(path: Binding<NavigationPath>) {
        self._path = path
        UINavigationBar.setAnimationsEnabled(false)
    }
    
    var body: some View {
        VStack {
            //MARK: - Header
            headerView
            
            //MARK: - Question
            questionView
            
            //MARK: - List
            questionListView
            
            //MARK: - Button
            buttonView
        }
        .padding(.top, 0)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .background(Color.background)
        .onAppear{
            animate = true
            viewModel.loadQuestion(for: .shopForCloth)
            withAnimation {
                optionsAppear = true
            }
            withAnimation(.easeInOut(duration: 0.5)) {
                progress = 0.1
            }
        }
        
    }
    
    private var headerView: some View {
        HeaderView(isHiddenBackButton: true, progress: progress) {
            path.removeLast()
        } cloneAction: {
            
        }
    }
    
    private var questionView: some View {
        VStack{
            HStack {
                Text("1 OF 10")
                    .fontModifier(font: .medium, size: 12, color: .roseBrown)
                    .foregroundColor(.roseBrown)
                    .padding(.vertical, 7)
                    .padding(.horizontal, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(Color.roseBrown.opacity(0.5), lineWidth: 1)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.roseBrown.opacity(0.1))
                            )
                    )
                    .padding(.top, 13)
                
                Spacer()
            }
            
            VStack{
                Text(viewModel.questionText)
                    .fontModifier(font: .bold, size: 22, color: .black)
                    .padding(.top, 14)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
        }
        .padding(.horizontal,24)
    }
    
    private var questionListView: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(Array(viewModel.options.enumerated()), id: \.element.id) { index, option in
                    OnboardingOption(
                        emoji: option.imageUrl ?? "",
                        text: option.text ?? "",
                        isSelected: selectedOption == option
                    )
                    .opacity(optionsAppear ? 1 : 0)
                    .offset(y: optionsAppear ? 0 : 20)
                    .animation(
                        .easeOut(duration: 0.5)
                        .delay(optionsAppear ? Double(index) * 0.1 : 0),
                        value: optionsAppear
                    )
                    .onTapGesture {
                        Utility.lightTouch()
                        selectedOption = option
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 1)
        }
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
            if let selectedOption = self.selectedOption{
                CacheObject.selectedOptionsRequest.append(SelectedOptionsRequest(questionId: self.viewModel.questionId, optionId: selectedOption.id, questionType: self.viewModel.questionType))
                path.append(OnBoardingFlow.lookingRightItemQuestionView.rawValue)
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 10)
        .opacity(animate ? 1 : 0)
        .animation(.easeOut(duration: 1.0), value: animate)
        .disabled(self.selectedOption == nil ? true : false)
    }
}
