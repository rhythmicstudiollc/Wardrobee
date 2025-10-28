//
//  LogoutViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 27/08/25.
//

import Foundation

class LogoutViewModel: ObservableObject {
    
    func logout(parameters:[String : Any],completion: @escaping () -> Void,failure: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            AuthService.shared.logout(parameters: parameters) { statusCode, response in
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
