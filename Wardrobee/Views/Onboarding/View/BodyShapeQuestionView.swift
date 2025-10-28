//
//  BodyShapeQuestionView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 16/07/25.
//

import SwiftUI

struct BodyShapeQuestionView: View {
    
    let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]
    
    @Binding var path: NavigationPath
    @StateObject private var viewModel = BodyShapeQuestionViewModel()
    @State private var isLoading = false
    @State private var animate = true
    @State private var progress = 0.9
    @State private var selectedOption: OptionsResponse?
    @State private var optionsAppear = false

    
    var body: some View {
        GeometryReader { geometry in
            VStack {
                //MARK: - Header
                headerView
                
                //MARK: - Question
                questionView
                
                //MARK: - List
                questionListView(geometry: geometry)
                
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
                viewModel.loadQuestion(for: viewModel.filterOptions(for: .yourGender))
                withAnimation {
                    optionsAppear = true
                }
                withAnimation(.easeInOut(duration: 0.5)) {
                    progress = 1.0
                }
            }
        }
    }
    
    private var headerView: some View {
        HeaderView(progress: progress) {
            CacheObject.selectedOptionsRequest.removeAll {
                $0.questionType == "style_are_you_drawn_to"
            }
            path.removeLast()
        } cloneAction: {
            
        }
    }
    
    private var questionView: some View {
        VStack{
            HStack {
                Text("10 OF 10")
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
    
    private func questionListView(geometry: GeometryProxy) -> some View {
        let safeWidth = max(geometry.size.width, 0)
        let horizontalPadding: CGFloat = 24 * 2
        let spacing: CGFloat = 10
        
        let itemWidth = max((safeWidth - horizontalPadding - spacing) / 2, 0)
        let itemHeight = itemWidth * 1.1
        
        return ScrollView() {
            LazyVGrid(columns: columns, spacing: spacing) {
                ForEach(Array(viewModel.options.enumerated()), id: \.element.id) { index, option in
                    BodyShapeOptionView(shapeImage: option.imageUrl ?? "", text: option.text ?? "", isSelected: selectedOption == option)
                        .frame(width: itemWidth, height: itemHeight)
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
            .padding(.top, 1)
            .padding(.horizontal, 24)
        }
        .scrollIndicators(.hidden)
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
                path.append(OnBoardingFlow.visualView.rawValue)
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 10)
        .opacity(animate ? 1 : 0)
        .animation(.easeOut(duration: 1.0), value: animate)
        .disabled(self.selectedOption == nil ? true : false)
    }
}
