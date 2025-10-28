//
//  ProfileViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 27/08/25.
//

import Foundation

class ProfileViewModel: ObservableObject {

    @Published var user: LoginResponse? = nil
    
    func fetchData(){
        if let userData = Utility.getUserData(){
            self.user = userData
        }
    }
}
