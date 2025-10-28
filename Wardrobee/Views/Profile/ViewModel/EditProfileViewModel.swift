//
//  EditProfileViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 28/08/25.
//

import Foundation
import UIKit

class EditProfileViewModel: ObservableObject {

    @Published var user: LoginResponse? = nil
    
    func fetchData(){
        if let userData = Utility.getUserData(){
            self.user = userData
        }
    }
    
    //MARK: - UPLOAD PROFILE IMAGE TO AWS
    func uploadProfileImageToAWS(selectedImage:UIImage? = nil,completionHandler: @escaping(_ profileURL: String) -> Void,failure: @escaping () -> Void) {
        if Utility.isInternetAvailable() {
            if let image = selectedImage {
                if let imageURL = Utility.writeImageToTemporaryDirectory(image: image) {
                    AWSS3Manager.shared.uploadImage(imageURL: imageURL,
                                                    bucketName: AWS_S3_BUCKET_NAME,
                                                    keyName: "\(Utility.getUserData()?.uid ?? "")/"+AWS_S3_PROFILE_FOLDER)
                    { progress, transferId in
                        print(progress)
                    } completion: { response, error in
                        DispatchQueue.main.async {
                            if let err = error {
                                Utility.showAlert(message: err.localizedDescription, style: .warning)
                                failure()
                            }
                            if let profileImageAwsURL = response as? String {
                                debugPrint("Profile image URL: ", profileImageAwsURL)
                                completionHandler(profileImageAwsURL)
                            }
                        }
                    }
                }
            }
        }else {
            Utility.showNoInternetConnectionAlertDialog()
        }
    }
    
    func updateUser(parameters:[String : Any],completion: @escaping () -> Void,failure: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            AuthService.shared.updateUser(parameters: parameters) { statusCode, response in
                if let res = response{
                    Utility.updateUserData(data: res)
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
    
    func storeMediaTemporarily(param: [String: Any]) {
        if Utility.isInternetAvailable() {
            AWSService.shared.storeImageTemporarily(parameters: param) { statusCode, response in
                //
            } failure: { error in
                debugPrint("Error in store media temporarily: ", error)
            }
        }else {
            Utility.showNoInternetConnectionAlertDialog()
        }
    }
}
