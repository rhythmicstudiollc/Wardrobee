//
//  StyleDrawnToQuestionView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 16/07/25.
//

import SwiftUI

struct StyleDrawnToQuestionView: View {
    
    @Binding var path: NavigationPath
    @StateObject private var viewModel = StyleDrawnToQuestionViewModel()
    @State private var isLoading = false
    @State private var animate = false
    @State private var progress = 0.8
    @State private var selectedOptions: Set<OptionsResponse> = []
    @State private var optionsAppear = false
    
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
            viewModel.loadQuestion(for: .styleAreYouDrawnTo)
            
            withAnimation {
                optionsAppear = true
            }
            
            withAnimation(.easeInOut(duration: 0.5)) {
                progress = 0.9
            }
        }
    }
    
    private var headerView: some View {
        HeaderView(progress: progress) {
            CacheObject.selectedOptionsRequest.removeAll {
                $0.questionType == "your_current_style"
            }
            path.removeLast()
        } cloneAction: { }
    }
    
    private var questionView: some View {
        VStack {
            HStack {
                Text("9 OF 10")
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
            
            VStack {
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
                    StyleOptionView(
                        title: option.text ?? "",
                        subTitle: option.subText ?? "",
                        isSelected: selectedOptions.contains(option)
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
                        toggleSelection(option)
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 1)
            .padding(.bottom, 1)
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
            if !self.selectedOptions.isEmpty {
                CacheObject.selectedOptionsRequest.append(
                    contentsOf: selectedOptions.map {
                        SelectedOptionsRequest(
                            questionId: viewModel.questionId,
                            optionId: $0.id,
                            questionType: viewModel.questionType
                        )
                    }
                )
                path.append(OnBoardingFlow.bodyShapeQuestionView.rawValue)
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 10)
        .opacity(animate ? 1 : 0)
        .animation(.easeOut(duration: 1.0), value: animate)
        .disabled(selectedOptions.isEmpty)
    }
    
    private func toggleSelection(_ option: OptionsResponse) {
        if selectedOptions.contains(option) {
            selectedOptions.remove(option)
        } else {
            selectedOptions.insert(option)
        }
    }
}
