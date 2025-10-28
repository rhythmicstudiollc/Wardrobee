//
//  GlobalData.swift
//  Orbitt
//
//  Created by Hardik Gajera on 28/08/25.
//

import Foundation

class GlobalData: ObservableObject {
    @Published var isUpdateUserData: Bool = false
    @Published var shouldFetchInspoData: Bool = true
}
