//
//  InspoView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 22/07/25.
//

import SwiftUI
import Kingfisher
import SafariServices

struct InspoView: View {
    
    @State var interestTags: [String] = ["Work", "Date Night", "Travel", "Chill", "Beach"]
    @State private var showLoginSheet = false
    @Binding var showBlur: Bool
    @State private var path = NavigationPath()
    @StateObject private var viewModel = InspoViewModel()
    @EnvironmentObject var globalData: GlobalData
    @State private var isLoading = false
    @State private var showContent = false
    @State private var selectedOptionsRequest:[SelectedOptionsRequest] = []
    @State private var trendingProductsState: [AIStylistProductResponse]? = nil
    
    var body: some View {
        NavigationStack(path: $path) {
            GeometryReader { geometry in
                VStack(spacing: 0){
                    //MARK: - Header
                    headerView

                    //MARK: - Content
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            aiStylistView
                                .opacity(showContent ? 1 : 0)
                                .offset(y: showContent ? 0 : 30)
                                .animation(.easeOut(duration: 0.5), value: showContent)
                                .padding(.horizontal,20)
                            
                            highlightView(geometry: geometry)
                                .opacity(showContent ? 1 : 0)
                                .offset(y: showContent ? 0 : 30)
                                .animation(.easeOut(duration: 0.5).delay(0.2), value: showContent)
                                .padding(.horizontal,20)

                            findThisLookView
                                .opacity(showContent ? 1 : 0)
                                .offset(y: showContent ? 0 : 30)
                                .animation(.easeOut(duration: 0.5).delay(0.4), value: showContent)
                                .padding(.horizontal,20)
                            
                            if trendingProductsState?.isEmpty == false{
                                trendingStyles(geometry: geometry)
                                    .opacity(showContent ? 1 : 0)
                                    .offset(y: showContent ? 0 : 30)
                                    .animation(.easeOut(duration: 0.5).delay(0.6), value: showContent)
                            }
                                
                        }
                        .padding(.vertical,20)
                    }
                    .padding(.bottom, UIApplication.shared.tabBarHeight + geometry.safeAreaInsets.bottom)
                }
                .navigationDestination(for: String.self) { screen in
                    switch screen {
                    case Inspo.profileView.rawValue:
                        ProfileView(path: $path,showBlur: $showBlur)
                    case Inspo.editProfileView.rawValue:
                        EditProfileView(path: $path)
                    case Inspo.accountSettingView.rawValue:
                        AccountSettingView(path: $path)
                    case Inspo.subscriptionView.rawValue:
                        SubscriptionView(dismissAction: {
                            
                        }, isFromProfile: true,path: $path)
                    case Inspo.deleteAccountView.rawValue:
                        DeleteAccountView(path: $path)
                    case Inspo.showMyLookView.rawValue:
                        ShowMyLookView(path: $path,selectedOptionsRequest: self.$selectedOptionsRequest, showBlur: $showBlur)
                    case Inspo.trendingStyleView.rawValue:
                        TreandingStyleListView(
                            path: $path,
                            trendingProducts: $trendingProductsState
                        )
                    case Inspo.showMyLookListView.rawValue:
                        ShowMyLookListView(path: $path,selectedOptionsRequest:$selectedOptionsRequest)
                    default:
                        EmptyView()
                    }
                }
            }
            .fullScreenCover(isPresented: $showLoginSheet) {
                LoginView(showBlur: $showBlur, dismissAction: {
                    viewModel.fetchData()
                    viewModel.userData(completion: {}, failure: {})
                })
            }
            .onAppear {
                if globalData.shouldFetchInspoData {
                    globalData.shouldFetchInspoData = false
                    // Load AI stylist filter options first, then questions
                    viewModel.isFilterLoading = true
                    Utility.aiStylistFilter {
                        viewModel.isFilterLoading = false
                        viewModel.loadQuestion(for: .wearToday)
                    }
                    
                    // Show content asynchronously
                    DispatchQueue.main.async {
                        showContent = true
                    }
                    
                    // Fetch necessary data
                    if Utility.isUserAlreadyLogin(){
                        viewModel.fetchData()
                        viewModel.userData(completion: {}, failure: {})
                        viewModel.deleteAccountReason(completion: {}, failure: {})
                    }
                    
                    // Prepare AIStylistRequest with selected options
                    var selectedOptions: [SelectedOptionsRequest] = []
                    if let savedOptions = Utility.getSelectedOptions(),!savedOptions.isEmpty {
                        selectedOptions = savedOptions
                    } else {
                        Utility.saveSelectedOptions(CacheObject.selectedOptionsRequest)
                        selectedOptions = CacheObject.selectedOptionsRequest
                    }
                    let data = AIStylistRequest(selectedOptions: selectedOptions)
                    let parameters = Utility.isUserAlreadyLogin() ? nil : data.toJSON()

                    viewModel.aiStylist(
                        parameters: parameters ?? [:],
                        completion: {
                            self.trendingProductsState = viewModel.aiStylistResponse?.trendingProducts
                        },
                        failure: {}
                    )
                }
            }
            .onChange(of: globalData.isUpdateUserData) { oldValue, newValue in
                if newValue {
                    self.viewModel.fetchData()
                    globalData.isUpdateUserData = false
                }
            }
            .ignoresSafeArea(.container, edges: .bottom)
        }
    }
    
    private var headerView: some View{
        HStack(spacing: 8){
            if let user = viewModel.user{
                Group {
                    if let profilePic = user.profilePic,
                       let url = URL(string: profilePic) {
                        KFImage(url)
                            .placeholder {
                                ZStack {
                                    Image("profile_placeholder")
                                        .resizable()
                                        .scaledToFill()
                                    
                                    ProgressView()
                                        .tint(.roseBrown)
                                }
                                .frame(width: 42, height: 42)
                                .clipShape(Circle())
                            }
                            .resizable()
                    } else {
                        Image("profile_placeholder")
                            .resizable()
                    }
                }
                .scaledToFill()
                .frame(width: 42, height: 42)
                .clipShape(Circle())
                .onTapGesture {
                    path.append(Inspo.profileView.rawValue)
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                let title = viewModel.user == nil ? "Welcome to" : "Wardrobee!"
                let subtitle = viewModel.user == nil ? "Wardrobee!" : viewModel.user?.fullName?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true ? "Anonymous" : viewModel.user?.fullName
                
                Text(title)
                    .fontModifier(font: .regular, size: 14, color: .black)
                Text(subtitle ?? "Anonymous")
                    .fontModifier(font: .bold, size: 24, color: .black)
            }
            .padding(.vertical,6)
            Spacer()
            Button(action: {
                print("Button tapped")
            }) {
                Image(.notificationIcon)
                    .resizable()
                    .scaledToFit()
                    .padding(9)
            }
            .frame(width: 40, height: 40)
            .background(.roseBrown)
            .cornerRadius(20)
        }
        .padding(.horizontal,20)
        
    }
    
    private var aiStylistView: some View {
        VStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text("AI Stylist")
                    .fontModifier(font: .bold, size: 16, color: .black)
                Text("What should I wear today?")
                    .fontModifier(font: .regular, size: 14, color: .placeholderGray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            CustomTagView(alignment: .leading, spacing: 5) {
                if viewModel.isFilterLoading {
                    loadingTagsView()
                } else {
                    stylistTagsView()
                }
            }
        }
        .padding(11)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(hex: "#F4F4F4"))
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color(hex: "#DCDCDC"), lineWidth: 0.3)
                )
        )
        .contentShape(Rectangle())
    }

    // MARK: - Loading Tags Placeholder
    @ViewBuilder
    private func loadingTagsView() -> some View {
        ForEach(interestTags, id: \.self) { tag in
            Text(tag)
                .fontModifier(font: .medium, size: 14, color: .black)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.black, lineWidth: 1)
                )
                .cornerRadius(4)
                .redacted(reason: self.viewModel.isFilterLoading ? .placeholder : [])
        }
    }

    // MARK: - AI Stylist Option Tags
    @ViewBuilder
    private func stylistTagsView() -> some View {
        ForEach(viewModel.aiStylistFilterOptionsResponse, id: \.id) { tag in
            Text(tag.title as? String ?? "")
                .fontModifier(font: .medium, size: 14, color: .black)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.black, lineWidth: 1)
                )
                .cornerRadius(4)
                .onTapGesture {
                    guard !viewModel.isFilterLoading else { return }
                    self.selectedOptionsRequest.removeAll()
                    self.selectedOptionsRequest.append(
                        SelectedOptionsRequest(
                            questionId: self.viewModel.wearToday?.id,
                            optionId: tag.id,
                            questionType: self.viewModel.wearToday?.questionType
                        )
                    )
                    path.append(Inspo.showMyLookView.rawValue)
                }
        }
    }
    
    private func highlightView(geometry: GeometryProxy) -> some View{
        let safeHeight = max(geometry.size.height, 0)
        let imageSize = safeHeight * 0.44
        let gradientSize = safeHeight * 0.25
        
        return ZStack {
            if let thumbnail = self.viewModel.aiStylistResponse?.shoppingResult?.thumbnail{
               KFImage(URL(string: thumbnail))
                    .placeholder {
                        Image("product_placeholder")
                            .resizable()
                            .redacted(reason: viewModel.isLoading ? .placeholder : [])
                    }
                   .fade(duration: 0.3)
                   .resizable()
                
            } else {
                Image("product_placeholder")
                    .resizable()
            }
            VStack {
                Spacer()
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.black.opacity(0.9),
                        Color.black.opacity(0.7),
                        Color.black.opacity(0.55),
                        Color.black.opacity(0.4),
                        Color.black.opacity(0.3),
                        Color.black.opacity(0.2),
                        Color.black.opacity(0.1),
                        Color.black.opacity(0.0)
                    ]),
                    startPoint: .bottom,
                    endPoint: .top
                )
                .frame(height: gradientSize)
                .frame(maxWidth: .infinity)
                .clipShape(
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                )
            }
            VStack{
                Spacer()
                VStack(alignment: .leading, spacing: 5) {
                    if let title = self.viewModel.aiStylistResponse?.shoppingResult?.title{
                        Text(title)
                            .fontModifier(font: .medium, size: 18, color: .white)
                    }

//                    Text("Discover the styles you love instantly matched, effortlessly shoppable.")
//                        .fontModifier(font: .regular, size: 12, color: .white)
//                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom,10)
                if let price = self.viewModel.aiStylistResponse?.shoppingResult?.price,
                   !price.isEmpty
                   || (self.viewModel.aiStylistResponse?.shoppingResult?.tag?.isEmpty == false) {

                    HStack {
                        if let price = self.viewModel.aiStylistResponse?.shoppingResult?.price {
                            Text(price)
                                .fontModifier(font: .medium, size: 16, color: .white)
                        }

                        Spacer()

                        if let tag = self.viewModel.aiStylistResponse?.shoppingResult?.tag {
                            Text(tag)
                                .fontModifier(font: .medium, size: 12, color: .black)
                                .padding(.vertical, 3)
                                .padding(.horizontal, 6)
                                .background(
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.white)
                                )
                        }
                    }
                }
            }
            .padding(.horizontal,16)
            .padding(.bottom,16)
            .frame(maxWidth: .infinity)
        }
        .frame(height: imageSize)
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .contentShape(Rectangle())
        .redacted(reason: viewModel.isLoading ? .placeholder : [])
        .onTapGesture {
            if let productLink = self.viewModel.aiStylistResponse?.shoppingResult?.productLink, !productLink.isEmpty {
                if let validURL = URL(string: productLink) {
                    UIApplication.shared.open(validURL)
                }
            }
        }
    }
    
    private var findThisLookView: some View{
        VStack(spacing: 12){
            Text("📸 Upload an outfit screenshot")
                .fontModifier(font: .bold, size: 16, color: .black)
                .multilineTextAlignment(.center)
            ButtonView(
                title: "Find this look",
                height: 35,
                backgroundColor: .black,
                borderColor: .white,
                textColor: .white,
                font: .medium,
                fontSize: 14,
                cornerRadius: 4,
                isLoading: $isLoading
            ) {
                if !Utility.isUserAlreadyLogin(){
                    showLoginSheet = true
                    withAnimation { showBlur = true }
                }
            }
        }
        .padding(11)
        .background{
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.init(hex: "030303").opacity(0.1), lineWidth: 0.5)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.init(hex: "F4F4F4"))
                )
        }
    }
    
    private func trendingStyles(geometry: GeometryProxy) -> some View {
        // Layout constants
        let horizontalPadding: CGFloat = 40
        let spacing: CGFloat = 10
        let itemWidth = max((geometry.size.width - horizontalPadding - spacing) / 2.05, 0)
        let rows = [GridItem(.flexible(), spacing: spacing)]
        
        return VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                Text("Trending Styles")
                    .fontModifier(font: .medium, size: 16, color: .black)
                
                Spacer()
                
                Button("See all") {
                    path.append(Inspo.trendingStyleView.rawValue)
                }
                .fontModifier(font: .medium, size: 14, color: .placeholderGray)
            }
            .padding(.horizontal,20)
            
            // Horizontal ScrollView for Trending Products
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHGrid(rows: rows, spacing: spacing) {
                    if viewModel.isLoading {
                        ForEach(0..<10, id: \.self) { _ in
                            TrendingView(
                                itemWidth: itemWidth
                            )
                            .redacted(reason: true ? .placeholder : [])
                        }
                    } else if let trendingProducts = self.trendingProductsState {
                        // Show real products
                        ForEach(trendingProducts, id: \.position) { product in
                            TrendingView(itemWidth: itemWidth, product: product)
                                .onTapGesture {
                                    if let productLink = product.productLink,
                                       let validURL = URL(string: productLink) {
                                        UIApplication.shared.open(validURL)
                                    }
                                }
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
}

