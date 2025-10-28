//
//  AnalyzingView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 21/07/25.
//

import SwiftUI

struct AnalyzingView: View {
    @Binding var path: NavigationPath
    @StateObject private var viewModel = ClothesQuestionViewModel()
    @State private var isLoading = false
    @State private var buttonEnable = false
    @State private var animate = false
    @State private var showProgress = false
    @State private var showProfile = false
    @State private var showGoals = false
    @State private var showPersonalisation = false
    @State private var showMonetization = false
    @State private var offsetY: CGFloat = UIScreen.main.bounds.height

    @State private var profileProgress = 0
    @State private var goalsProgress = 0
    @State private var personalisationProgress = 0

    var body: some View {
        VStack {
            VStack(spacing: 30) {
                titleView
                progressView
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 24)

            buttonView
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .background(Color.background)
        .onAppear {
            animate = true
            startProfileProgress()
        }
        .overlay(
            Group {
                if showMonetization {
                    MonetizationView {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            showMonetization = false
                        }
                    }
                    .offset(y: offsetY)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            offsetY = 0
                        }
                    }
                    .onDisappear {
                        offsetY = UIScreen.main.bounds.height
                    }
                }
            }
        )
    }

    // MARK: - Title
    private var titleView: some View {
        Text("We’re curating looks just for you! 🫶")
            .fontModifier(font: .medium, size: 20, color: .black)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 70)
    }

    // MARK: - Progress View
    private var progressView: some View {
        VStack(spacing: 12) {
            ProgressRow(title: "Profile", value: profileProgress)
                .opacity(showProfile ? 1 : 0)
            ProgressRow(title: "Goals", value: goalsProgress)
                .opacity(showGoals ? 1 : 0)
            ProgressRow(title: "Personalisation", value: personalisationProgress)
                .opacity(showPersonalisation ? 1 : 0)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func ProgressRow(title: String, value: Int) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text(title)
                    .fontModifier(font: .medium, size: 12, color: .black)
                Spacer()
                Text("\(value)%")
                    .fontModifier(font: .medium, size: 12, color: .placeholderGray)
            }
            CustomProgressBar(value: CGFloat(value) / CGFloat(100))
        }
    }

    // MARK: - Button
    private var buttonView: some View {
        ButtonView(
            title: "Next",
            backgroundColor: .black,
            borderColor: .white,
            textColor: .white,
            font: .medium,
            fontSize: 16,
            cornerRadius: 10,
            enable: buttonEnable, isLoading: $isLoading
        ) {
            showMonetization = true
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 10)
        .opacity(animate ? 1 : 0)
        .animation(.easeOut(duration: 1.0), value: animate)
        .disabled(!self.buttonEnable)
    }

    // MARK: - Progress Functions
    private func startProfileProgress() {
        showProfile = true
        runProgressBinding($profileProgress) {
            startGoalsProgress()
        }
    }

    private func startGoalsProgress() {
        showGoals = true
        runProgressBinding($goalsProgress) {
            startPersonalisationProgress()
        }
    }

    private func startPersonalisationProgress() {
        showPersonalisation = true
        runProgressBinding($personalisationProgress) {
            buttonEnable = true
        }
    }

    // Utility function to run a timer that increments progress
    private func runProgressBinding(_ progress: Binding<Int>, completion: @escaping () -> Void) {
        var current = 0
        Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { timer in
            current += 1
            progress.wrappedValue = current
            if current >= 100 {
                timer.invalidate()
                completion()
            }
        }
    }
}
