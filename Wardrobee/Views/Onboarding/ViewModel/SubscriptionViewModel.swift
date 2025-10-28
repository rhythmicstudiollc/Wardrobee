//
//  SubscriptionViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 12/08/25.
//

import SwiftUI

class SubscriptionViewModel: ObservableObject {
   
    @Published var user: LoginResponse?
    @Published var isLoading: Bool = false
    
    func updateUser(parameters:[String : Any],completion: @escaping () -> Void,failure: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            self.isLoading = true
            AuthService.shared.updateUser(parameters: parameters) { statusCode, response in
                self.isLoading = false
                if let res = response{
                    Utility.updateUserData(data: res)
                }
                completion()
            } failure: { error in
                self.isLoading = false
                failure()
                print(error)
                Utility.showAlert(message: error, style: .warning)
            }
        }else{
            Utility.showNoInternetConnectionAlertDialog()
        }
    }
}
