//
//  UserData.swift
//  Barber2Go
//
//  Created by Hardik Gajera on 19/08/24.
//

import Foundation
import ObjectMapper
extension Utility {
    
    class func saveUserData(data: [String: Any]){
        UserDefaults.standard.setValue(data, forKey: USER_DATA)
        UserDefaults.standard.setValue("1", forKey: IS_LOGIN)
    }
    
    class func getUserData() -> LoginResponse?{
        if let data = UserDefaults.standard.value(forKey: USER_DATA) as? [String: Any]{
            let dic = LoginResponse(JSON: data)
            return dic
        }
        return nil
    }
    
    class func isUserAlreadyLogin() -> Bool{
        var  isLogin : Bool
        isLogin = false
        if (UserDefaults.standard.object(forKey: IS_LOGIN) != nil) {
            let isUserLogin = (UserDefaults.standard.object(forKey: IS_LOGIN) as? String)!
            if (isUserLogin=="1") {
                isLogin = true
            }
        }
        return isLogin
        
    }
    
    class func currentUserId() -> String {
        if Utility.isUserAlreadyLogin(){
            return Utility.getUserData()?.uid ?? ""
        }
        return ""
    }
    
    class func removeUserData(){
        UserDefaults.standard.removeObject(forKey: USER_DATA)
        UserDefaults.standard.removeObject(forKey: SELECTED_OPTIONS)
        UserDefaults().set(nil, forKey: IS_LOGIN)
    }
    
    class func saveUserLoginCredentials(data: [String: Any]){
        UserDefaults.standard.setValue(data, forKey: "USER_LOGIN_DATA")
    }
    
    class func removeUserLoginCredentials(){
        UserDefaults.standard.removeObject(forKey: "USER_LOGIN_DATA")
    }
    
    class func getAccessToken() -> String?{
        if let token = getUserData()?.authentication?.accessToken{
            return token
        }
        return nil
    }

    class func updateUserData(data: LoginResponse){
        let data = data
        data.authentication = Utility.getUserData()?.authentication
        self.saveUserData(data: data.toJSON())
    }
    
    class func saveSelectedOptions(_ history: [SelectedOptionsRequest]) {
        let jsonString = history.toJSONString(prettyPrint: true)
        UserDefaults.standard.set(jsonString, forKey: SELECTED_OPTIONS)
        UserDefaults.standard.synchronize()
    }

    class func getSelectedOptions() -> [SelectedOptionsRequest]? {
        if let jsonString = UserDefaults.standard.string(forKey: SELECTED_OPTIONS),
           let history = Mapper<SelectedOptionsRequest>().mapArray(JSONString: jsonString) {
            return history
        }
        return nil
    }
    
    class func questionnaires(completion: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            AuthService.shared.questionnaires(url: questionnairesURL) { statusCode, response in
                CacheObject.questionnairesResponse = response
                if let questionnaires = CacheObject.questionnairesResponse {
                    let urls = questionnaires
                        .compactMap { $0.options }
                        .flatMap { $0 }
                        .compactMap { $0.imageUrl }
                    if !urls.isEmpty {
                        Utility.preloadMedia(urls) {
                            //
                        }
                    }
                }
                completion()
            } failure: { error in
                print(error)
                Utility.showAlert(message: error, style: .warning)
            }
        }else{
            Utility.showNoInternetConnectionAlertDialog()
        }
    }
    
    class func aiStylistFilter(completion: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            InspoService.shared.aiStylistFilter(url: aiStylistFilterURL) { statusCode, response in
                CacheObject.aiStylistFilterResponse = response
                completion()
            } failure: { error in
                print(error)
                Utility.showAlert(message: error, style: .warning)
            }
        }else{
            Utility.showNoInternetConnectionAlertDialog()
        }
    }

}
