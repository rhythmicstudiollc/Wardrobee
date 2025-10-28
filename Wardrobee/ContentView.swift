//
//  ContentView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 14/07/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image("app_name")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
    }
}

#Preview {
    ContentView()
}
