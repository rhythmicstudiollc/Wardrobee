//
//  TreandingStyleListView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 25/09/25.
//

import SwiftUI

struct TreandingStyleListView: View {
    
    @Binding var path: NavigationPath
    @StateObject private var viewModel = TreandingStyleListViewModel()
    @Binding var trendingProducts: [AIStylistProductResponse]?
    
    var body: some View {
        GeometryReader { geometry in
            VStack {
                //MARK: - Header
                headerView
                Spacer()
                
                //MARK: - Result
                if let shoppingResult = viewModel.trendingProducts, !shoppingResult.isEmpty, !viewModel.isLoading {
                    result(geometry: geometry)
                } else if viewModel.isLoading {
                    result(geometry: geometry)
                } else {
                    VStack(alignment: .center, spacing: 10) {
                        Text("No results found.")
                            .fontModifier(font: .bold, size: 20, color: .black)
                        Text("We couldn’t find what you’re looking for. Please try again later")
                            .fontModifier(font: .regular, size: 16, color: Color(hex: "#858585"))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity, alignment: .center)
                    Spacer()
                }
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(true)
        .background(Color.background)
        .background(EnablePopGesture())
        .onAppear{
            viewModel.trendingProducts = self.trendingProducts
            let selectedOptions: [SelectedOptionsRequest]
            if let savedOptions = Utility.getSelectedOptions(),!savedOptions.isEmpty  {
                selectedOptions = savedOptions
            } else {
                Utility.saveSelectedOptions(CacheObject.selectedOptionsRequest)
                selectedOptions = CacheObject.selectedOptionsRequest
            }
            if viewModel.trendingProducts?.isEmpty == true{
                let data = AIStylistRequest(selectedOptions: selectedOptions)
                let parameters = Utility.isUserAlreadyLogin() ? nil : data.toJSON()
                viewModel.aiStylist(url: aiStylistURL + "?count=\(self.viewModel.count)", parameters: parameters ?? [:], completion: {}, failure: {})
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HeaderView(isHidderProgessBar:true, isHeaderLabelShow: true, headerLabel: "Trending Style") {
            path.removeLast()
        } cloneAction: {
            // Extra action if needed
        }
    }
    
    private func result(geometry: GeometryProxy) -> some View {
        let spacing: CGFloat = 16
        let horizontalPadding: CGFloat = 20
        let safeWidth = max(geometry.size.width, 0)
        let itemWidth = max((safeWidth - (horizontalPadding * 2) - spacing) / 2, 0)
        
        let columns = Array(repeating: GridItem(.flexible(), spacing: spacing), count: 2)
        
        return VStack(alignment: .leading, spacing: 10) {
            // MARK: - Results Grid
            ScrollView(.vertical, showsIndicators: false) {
                VStack{
                    LazyVGrid(columns: columns, spacing: spacing) {
                        
                        // MARK: Loading Placeholder
                        if viewModel.isLoading {
                            ForEach(0..<10, id: \.self) { _ in
                                TrendingView(itemWidth: itemWidth)
                                    .redacted(reason: true ? .placeholder : [])
                            }
                        } else if let shoppingResult = viewModel.trendingProducts {
                            ForEach(shoppingResult) { product in
                                TrendingView(itemWidth: itemWidth, product: product)
                                    .onTapGesture { openProduct(product) }
                                    .onAppear { loadNextPageIfNeeded(for: product, in: shoppingResult) }
                            }
                        }
                    }
                    
                    if self.viewModel.isAnimatingBottomLoader{
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .roseBrown))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.bottom)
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
        
        loadNextPage()
    }
    
    private func loadNextPage() {
        self.viewModel.isAnimatingBottomLoader = true
        // Prepare AIStylistRequest with selected options
        let selectedOptions: [SelectedOptionsRequest]
        if let savedOptions = Utility.getSelectedOptions(),!savedOptions.isEmpty  {
            selectedOptions = savedOptions
        } else {
            Utility.saveSelectedOptions(CacheObject.selectedOptionsRequest)
            selectedOptions = CacheObject.selectedOptionsRequest
        }
        let data = AIStylistRequest(selectedOptions: selectedOptions)
        let parameters = Utility.isUserAlreadyLogin() ? nil : data.toJSON()
        viewModel.aiStylist(url: aiStylistURL + "?count=\(self.viewModel.count)", parameters: parameters ?? [:], completion: {}, failure: {})
    }
}
