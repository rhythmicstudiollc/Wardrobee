//
//  DeleteAccountViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 27/08/25.
//

import Foundation

class DeleteAccountViewModel: ObservableObject {
    
    func deleteAccountReason(completion: @escaping () -> Void,failure: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            AuthService.shared.deleteAccountReason { statusCode, response in
                if let res = response{
                    CacheObject.deleteAccountReasonResponse = res
                }
                completion()
            } failure: { error in
                failure()
                Utility.showAlert(message: error, style: .warning)
            }
        }else{
            Utility.showNoInternetConnectionAlertDialog()
        }
    }
    
    func deleteAccount(parameters:[String : Any],completion: @escaping () -> Void,failure: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            AuthService.shared.deleteAccount(parameters: parameters) { statusCode, response in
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
