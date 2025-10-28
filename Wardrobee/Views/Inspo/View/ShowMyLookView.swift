//
//  ShowMyLookView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 29/08/25.
//

import SwiftUI

struct ShowMyLookView: View {
    
    @Binding var path: NavigationPath
    @State private var isLoading = false
    @State private var animate = false
    @State var wearTodayTags: [String] = ["Work", "Date Night", "Travel", "Chill", "Beach"]
    @State var videViewTags: [String] = ["Clean", "Streetwear", "Romantic", "Y2K"]
    @StateObject private var viewModel = ShowMyLookViewModel()
    @Binding var selectedOptionsRequest: [SelectedOptionsRequest]
    @State private var showLoginSheet = false
    @Binding var showBlur: Bool
    @State private var value: Double = 0
    @EnvironmentObject var globalData: GlobalData
    @State private var lowerValue: Double = 20
    @State private var upperValue: Double = 200
    
    var body: some View {
        GeometryReader { geometry in
            ZStack{
                VStack(spacing: 0){
                    //MARK: - HeaderView
                    headerView
                    ScrollView{
                        VStack(spacing: 20){
                            wearTodayView
                            //                        videView
                            budgetView
                            clothingCategoryView
                            colorView
                        }
                        .padding(20)
                    }
                    .padding(.bottom, geometry.safeAreaInsets.bottom + 90)
                    //MARK: - Result
//                    result(geometry: geometry)
                }
                VStack{
                    Spacer()
                    Rectangle()
                        .fill(.regularMaterial)
                        .mask(
                            LinearGradient(
                                colors: [.white,.white.opacity(0.95),.clear],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .frame(height: geometry.safeAreaInsets.bottom + 80)
                }
                VStack{
                    Spacer()
                    //MARK: - ButtonView
                    buttonView
                        .padding(.bottom, geometry.safeAreaInsets.bottom == 0 ? 10 : geometry.safeAreaInsets.bottom + 10)
                }
            }
            .toolbar(.hidden, for: .tabBar)
            .navigationBarBackButtonHidden(true)
            .background(Color.background)
            .ignoresSafeArea(.container,edges: .bottom)
            .background(EnablePopGesture())
            .onAppear{
                viewModel.isFilterLoading = true
                Utility.aiStylistFilter {
                    viewModel.isFilterLoading = false
                    viewModel.loadQuestion()
                    // Remove any previous selection for this questionType
                    if let budget = viewModel.budget{
                        if let minBudget = budget.aiStylistFilterOptions?.first,let maxBudget = budget.aiStylistFilterOptions?.last{
                            self.selectedOptionsRequest.removeAll { $0.questionType == budget.questionType }
                            // Add the new selection
                            self.selectedOptionsRequest.append(
                                SelectedOptionsRequest(
                                    questionId: budget.id,
                                    optionId: minBudget.id,
                                    questionType: budget.questionType,
                                    optionText: "\(Int(lowerValue))"
                                )
                            )
                            
                            self.selectedOptionsRequest.append(
                                SelectedOptionsRequest(
                                    questionId: budget.id,
                                    optionId: maxBudget.id,
                                    questionType: budget.questionType,
                                    optionText: "\(Int(upperValue))"
                                )
                            )
                            
                            print(self.selectedOptionsRequest.toJSON())
                            
                        }
                    }
                }
            }
            .fullScreenCover(isPresented: $showLoginSheet) {
                LoginView(showBlur: $showBlur, dismissAction: {
                    self.globalData.isUpdateUserData = true
//                    self.viewModel.isLoading = true
//                    let data = AIStylistRequest(selectedOptions: self.selectedOptionsRequest)
//                    viewModel.aiStylist(url: aiStylistFilterDataURL + "?count=\(self.viewModel.count)", parameters: data.toJSON(), completion: {}, failure: {})
                })
            }
        }
    }
    
    private var headerView:some View{
        HStack(spacing: 10) {
            backButton
            Text("Wardrobee AI Stylist")
                .fontModifier(font: .bold, size: 24, color: .roseBrown)
                .frame(maxWidth: .infinity,alignment: .leading)
            
        }
        .padding(.horizontal, 24)
        .frame(height: 50)
        .frame(maxWidth: .infinity)
    }
    
    var backButton: some View{
        Button(action: {
            self.path.removeLast()
        }) {
            Image(.directionLeftIcon)
                .resizable()
                .frame(width: 24, height: 24)
                .foregroundColor(.black)
        }
    }
    
    private var buttonView: some View {
        ButtonView(
            title: "Show my look",
            backgroundColor: .black,
            borderColor: .white,
            textColor: .white,
            font: .medium,
            fontSize: 16,
            cornerRadius: 10,
            isLoading: self.$viewModel.isLoading
        ) {
            if Utility.isUserAlreadyLogin() {
//                viewModel.isLoading = true
//                let data = AIStylistRequest(selectedOptions: self.selectedOptionsRequest)
//                
//                // Reset scroll position before making the API call
//                viewModel.count = 0
//                viewModel.aiStylist(url: aiStylistFilterDataURL + "?count=\(self.viewModel.count)",
//                                  parameters: data.toJSON(),
//                                  completion: {},
//                                  failure: {})
                print(self.selectedOptionsRequest.toJSON())
                path.append(Inspo.showMyLookListView.rawValue)
            } else {
                showLoginSheet = true
                withAnimation { showBlur = true }
            }
        }
        .padding(.horizontal, 24)
        .disabled(self.selectedOptionsRequest.isEmpty)
    }
    
    private var wearTodayView: some View{
        VStack(spacing: 10){
            if let wearToday = viewModel.wearToday{
                if let title = wearToday.title{
                    Text(title)
                        .fontModifier(font:.bold,size: 16,color:.black)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity,alignment: .leading)
                }
            }
            customTagView(tags: viewModel.wearToday?.aiStylistFilterOptions ?? [] , isWearToday: true, questionType: viewModel.wearToday?.questionType)
        }
    }
    
    private var videView: some View{
        VStack(spacing: 10){
            if let yourVibe = viewModel.yourVibe{
                if let title = yourVibe.title{
                    Text(title)
                        .fontModifier(font:.bold,size: 16,color:.black)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity,alignment: .leading)
                }
            }
            customTagView(tags: viewModel.yourVibe?.aiStylistFilterOptions ?? [], isWearToday: false, questionType: viewModel.yourVibe?.questionType)
        }
    }
    
    private var budgetView: some View{
        VStack(spacing: 0){
            if let budget = viewModel.budget{
                if let title = budget.title,let minBudget = budget.aiStylistFilterOptions?.first,let maxBudget = budget.aiStylistFilterOptions?.last{
                    HStack{
                        Text(title)
                            .fontModifier(font:.bold,size: 16,color:.black)
                        Spacer()
//                        Text("$\(Int(value)) - $\(maxBudget.title as? Int ?? 0)")
//                            .fontModifier(font:.bold,size: 14,color:.black)
                    }
                    CustomRangeSlider(lowerValue: $lowerValue, upperValue: $upperValue, range:  Double(minBudget.title as? Int ?? 0)...Double(maxBudget.title as? Int ?? 0))
                        .onChange(of: lowerValue) { oldValue, newValue in
                            updateBudgetSelection(
                                questionId: budget.id,
                                questionType: budget.questionType,
                                lower: lowerValue,
                                upper: upperValue,
                                minOptionId: minBudget.id,
                                maxOptionId: maxBudget.id
                            )
                        }
                        .onChange(of: upperValue) { oldValue, newValue in
                            updateBudgetSelection(
                                questionId: budget.id,
                                questionType: budget.questionType,
                                lower: lowerValue,
                                upper: upperValue,
                                minOptionId: minBudget.id,
                                maxOptionId: maxBudget.id
                            )
                        }
                        .padding(.top,10)
                    HStack{
                        Text("$\(Int(lowerValue))")
                            .fontModifier(font:.bold,size: 14,color:.black)
                        Spacer()
                        Text("$\(Int(upperValue))")
                            .fontModifier(font:.bold,size: 14,color:.black)
                    }
                }
            }
        }
    }

    private func updateBudgetSelection(
        questionId: Int?,
        questionType: String?,
        lower: Double,
        upper: Double,
        minOptionId: Int?,
        maxOptionId: Int?
    ) {
        // Remove any existing entries for this question
        self.selectedOptionsRequest.removeAll { $0.questionId == questionId }

        // Add new entry for the min (lower) value
        if let minOptionId = minOptionId {
            self.selectedOptionsRequest.append(
                SelectedOptionsRequest(
                    questionId: questionId,
                    optionId: minOptionId,
                    questionType: questionType,
                    optionText: "\(Int(lower))"
                )
            )
        }

        // Add new entry for the max (upper) value
        if let maxOptionId = maxOptionId {
            self.selectedOptionsRequest.append(
                SelectedOptionsRequest(
                    questionId: questionId,
                    optionId: maxOptionId,
                    questionType: questionType,
                    optionText: "\(Int(upper))"
                )
            )
        }
    }
    
    private var clothingCategoryView: some View{
        VStack(spacing: 10){
            if let category = viewModel.category{
                if let title = category.title{
                    Text(title)
                        .fontModifier(font:.bold,size: 16,color:.black)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity,alignment: .leading)
                }
            }
            customTagView(tags: viewModel.category?.aiStylistFilterOptions ?? [] , isWearToday: true, questionType: viewModel.category?.questionType)
        }
    }
    
    private var colorView: some View{
        VStack(spacing: 10){
            if let colors = viewModel.colors{
                if let title = colors.title{
                    Text(title)
                        .fontModifier(font:.bold,size: 16,color:.black)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity,alignment: .leading)
                }
            }
            customTagView(tags: viewModel.colors?.aiStylistFilterOptions ?? [] , isWearToday: true,isShowColor: true, questionType: viewModel.colors?.questionType)
        }
    }
    
    private func customTagView(tags: [AIStylistFilterOptionsResponse], isWearToday: Bool,isShowColor: Bool = false,questionType:String?) -> some View {
        CustomTagView(alignment: .leading, spacing: 8) {
            ForEach(tags, id: \.id) { tag in
                let title = tag.title as? String ?? ""
                let colors = tag.colorCode ?? ""
                let isSelected = self.selectedOptionsRequest.contains { $0.questionType == questionType && $0.optionId == tag.id }
                HStack(spacing: 10){
                    if isShowColor{
                        Circle()
                            .fill(Color.init(hex: colors))
                            .frame(width: 20, height: 20)
                    }
                    Text(title)
                        .fontModifier(font: .medium, size: 14, color: isSelected ? .white : .black)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(isSelected ? .roseBrown : Color(hex: "#EAEAEA"))
                .cornerRadius(4)
                .redacted(reason: self.viewModel.isFilterLoading ? .placeholder : [])
                .onTapGesture {
                    guard !viewModel.isFilterLoading, let optionId = tag.id else { return }
                    
                    let questionId = isWearToday
                        ? viewModel.wearToday?.id
                        : viewModel.yourVibe?.id
                    
                    // Remove any previous selection for this questionType
                    self.selectedOptionsRequest.removeAll { $0.questionType == questionType }
                    
                    // Add the new selection
                    self.selectedOptionsRequest.append(
                        SelectedOptionsRequest(
                            questionId: questionId,
                            optionId: optionId,
                            questionType: questionType
                        )
                    )
                }
            }
        }
    }
    
    private func result(geometry: GeometryProxy) -> some View {
        let spacing: CGFloat = 16
        let horizontalPadding: CGFloat = 20
        let safeWidth = max(geometry.size.width, 0)
        let itemWidth = max((safeWidth - (horizontalPadding * 2) - spacing) / 2, 0)
        
        let columns = Array(repeating: GridItem(.flexible(), spacing: spacing), count: 2)
        
        return VStack(alignment: .leading, spacing: 10) {
            
            // MARK: - Title
            if let shoppingResult = viewModel.shoppingFilterResult, !shoppingResult.isEmpty {
                Text("Results")
                    .fontModifier(font: .medium, size: 16, color: .black)
            }
            
            // MARK: - Results Grid
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    VStack{
                        if let shoppingResult = viewModel.shoppingFilterResult {
                            LazyVGrid(columns: columns, spacing: spacing) {
                                ForEach(shoppingResult) { product in
                                    TrendingView(itemWidth: itemWidth, product: product)
                                        .onTapGesture {
                                            openProduct(product)
                                        }
                                        .onAppear {
                                            loadNextPageIfNeeded(for: product, in: shoppingResult)
                                        }
                                }
                            }
                            .id("topAnchor") // Anchor for scroll-to-top
                        }
                        if self.viewModel.isAnimatingBottomLoader{
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .roseBrown))
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.bottom, geometry.safeAreaInsets.bottom + 90)
                }
                .onChange(of: viewModel.scrollToTopTrigger) { _, _ in
                    proxy.scrollTo("topAnchor", anchor: .top)
                }
            }
        }
        .padding(.top, 20)
        .padding(.horizontal, horizontalPadding)
    }
    
    private func openProduct(_ product: AIStylistProductResponse) {
        if let urlString = product.productLink,
           let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }

    private func loadNextPageIfNeeded(for product: AIStylistProductResponse,
                                      in shoppingResult: [AIStylistProductResponse]) {
        guard product == shoppingResult.last,
              !viewModel.hasMorePage,
              !viewModel.noMoreData else { return }
        self.viewModel.isAnimatingBottomLoader = true
        loadNextPage()
    }
    
    private func loadNextPage() {
        let data = AIStylistRequest(selectedOptions: self.selectedOptionsRequest)
        viewModel.aiStylist(url: aiStylistFilterDataURL + "?count=\(self.viewModel.count)", parameters: data.toJSON(), completion: {}, failure: {})
    }
}
