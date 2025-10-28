//
//  AgeQuestionView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 15/07/25.
//

import SwiftUI

struct AgeQuestionView: View {
    
    @Binding var path: NavigationPath
    @StateObject private var viewModel = AgeQuestionViewModel()
    @State private var isLoading = false
    @State private var animate = false
    @State private var isShowTextField = false
    @State private var progress = 0.6
    @State private var age: String = ""
    
    var body: some View {
        VStack {
            //MARK: - Header
            headerView
            
            //MARK: - Question
            questionView
            
            //MARK: - TextField
            if isShowTextField{
                textFieldView
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            
            Spacer()
            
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
            viewModel.loadQuestion(for: .yourAge)
            withAnimation {
                isShowTextField = true
            }
            withAnimation(.easeInOut(duration: 0.5)) {
                progress = 0.7
            }
        }
    }
    
    private var headerView: some View {
        HeaderView(progress: progress) {
            CacheObject.selectedOptionsRequest.removeLast()
            path.removeLast()
        } cloneAction: {
            
        }
    }
    
    private var questionView: some View {
        VStack{
            HStack {
                Text("7 OF 10")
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
    
    private var textFieldView: some View {
        TextFieldView(
            placeholder: "Enter your age",
            text: $age,
            keyboardType: .numberPad,
            limit: 3
        )
        .padding(.horizontal, 24)
        .opacity(isShowTextField ? 1 : 0)
        .offset(y: isShowTextField ? 0 : 20)
        .animation(
            .easeOut(duration: 0.5)
            .delay(0),
            value: isShowTextField
        )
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
            CacheObject.selectedOptionsRequest.append(SelectedOptionsRequest(questionId: self.viewModel.questionId, questionType: self.viewModel.questionType,optionText:age))
            path.append(OnBoardingFlow.representsYourCurrentStyleQuestionView.rawValue)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 10)
        .opacity(animate ? 1 : 0)
        .animation(.easeOut(duration: 1.0), value: animate)
        .disabled(age.isEmpty || (Int(age) ?? 0) == 0 || (Int(age) ?? 0) <= 13)
    }
}
