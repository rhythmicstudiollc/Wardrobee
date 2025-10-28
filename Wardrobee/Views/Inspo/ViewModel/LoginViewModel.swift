//
//  LoginViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 27/08/25.
//

import UIKit

class LoginViewModel: ObservableObject {

    @Published var user: LoginResponse?
    
    func socialLogin(parameters:[String : Any],completion: @escaping () -> Void,failure: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            AuthService.shared.socialLogin(parameters: parameters) { statusCode, response in
                if let res = response{
                    Utility.saveUserData(data: res.toJSON())
                }
                completion()
            } failure: { error in
                failure()
                print(error)
                Utility.showAlert(message: error, style: .warning)
            }
        }else{
            Utility.showNoInternetConnectionAlertDialog()
        }
    }

}
