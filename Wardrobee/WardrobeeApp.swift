//
//  WardrobeeApp.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 14/07/25.
//

import SwiftUI
import IQKeyboardManagerSwift
import FirebaseCore

@main
struct WardrobeeApp: App {
      
    init() {
        FirebaseApp.configure()
        IQKeyboardManager.shared.isEnabled = true
        IQKeyboardManager.shared.resignOnTouchOutside = true
        AWSConfiguration.shared.initializeS3()
    }
    @State private var showSplash = true
    @AppStorage(IS_FINISH_ONBOARDING) private var isFinishOnBoarding: Bool = false
    @StateObject private var globalData = GlobalData()

    var body: some Scene {
        WindowGroup {
            if showSplash {
                ContentView()
                    .onAppear {
                        self.loadInitialData()
                    }
            } else {
                if isFinishOnBoarding || (Utility.isUserAlreadyLogin() && Utility.getUserData()?.isProfileCompleted == true){
                    TabBarView()
                        .environmentObject(globalData)
                }else{
                    WelcomeView()
                        .environmentObject(globalData)
                }
            }
        }
    }
    
    private func loadInitialData() {
        Utility.questionnaires {
            DispatchQueue.main.async {
                showSplash = false
            }
        }
    }
}
