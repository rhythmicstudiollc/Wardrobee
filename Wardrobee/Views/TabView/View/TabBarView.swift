//
//  TabView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 22/07/25.
//

import SwiftUI

struct TabBarView: View {
    @State private var selectedTab = 0
    @State private var showBlur = false
    
    init() {
        let image = UIImage.gradientImageWithBounds(
            bounds: CGRect( x: 0, y: 0, width: UIScreen.main.scale, height: 19),
            colors: [
                UIColor.clear.cgColor,
                UIColor.placeholderGray.withAlphaComponent(0.03).cgColor,
                UIColor.placeholderGray.withAlphaComponent(0.1).cgColor
            ]
        )

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.white
                
        appearance.backgroundImage = UIImage()
        appearance.shadowImage = image
        
        // Custom tab bar font
        let normalAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: FontStyle.medium.fontName, size: 12)!
        ]
        let selectedAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: FontStyle.bold.fontName, size: 12)!
        ]
        
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = normalAttrs
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = selectedAttrs
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        
        UINavigationBar.setAnimationsEnabled(true)
    }

    
    var body: some View {
        ZStack{
            TabView(selection: $selectedTab) {
                InspoView(showBlur: $showBlur)
                    .tabItem {
                        VStack {
                            Image(.inspoTabIcon)
                                .renderingMode(.template)
                            Text("Inspo")
                        }
                    }
                    .tag(0)
                
                UploadView()
                    .tabItem {
                        VStack {
                            Image(.uploadTabIcon)
                                .renderingMode(.template)
                            Text("Upload")
                        }
                    }
                    .tag(1)
                
                CommunityView()
                    .tabItem {
                        VStack {
                            Image(.communityTabIcon)
                                .renderingMode(.template)
                            Text("Community")
                        }
                    }
                    .tag(2)
                
                SavedboardView()
                    .tabItem {
                        VStack {
                            Image(.savedboardTabIcon)
                                .renderingMode(.template)
                            Text("Saved board")
                        }
                    }
                    .tag(3)
            }
            .accentColor(.black)
            
            // MARK: - Global Blur (on top of the TabView)
            if showBlur {
                CustomBlurView(color: .black, alpha: 0.3, radius: 3)
                    .ignoresSafeArea()
            }
        }
    }
}

#Preview {
    TabBarView()
}
