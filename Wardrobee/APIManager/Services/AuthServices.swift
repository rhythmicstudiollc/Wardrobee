//
//  AuthServices.swift
//  Declic
//
//  Created by Jain Sejal on 18/10/23.
//

import Foundation

class AuthService {
    static let shared = {AuthService()}()
    
    //MARK: - Questionnaires
    func questionnaires(url: String, success: @escaping (Int, [QuestionnairesResponse]?) -> (), failure: @escaping (String) -> ()) {
        if let res = CacheObject.questionnairesResponse{
            success(200,res)
        }else{
            APIManager.shared.requestAPIWithGetMethod(method: .get, urlString: url) { statusCode, response in
                success(statusCode, response.questionnairesResponse)
            } failure: { statusCode, error in
                failure(error)
            }
        }
    }
    
    //MARK: - Delete Account Reason
    func deleteAccountReason(success: @escaping (Int, [DeleteAccountReasonResponse]?) -> (), failure: @escaping (String) -> ()) {
        if let res = CacheObject.deleteAccountReasonResponse{
            success(200,res)
        }else{
            APIManager.shared.requestAPIWithGetMethod(method: .get, urlString: deleteAccountReasonURL) { statusCode, response in
                success(statusCode, response.deleteAccountReasonResponse)
            } failure: { statusCode, error in
                failure(error)
            }
        }
    }
    
    //MARK: - SOCIAL LOGIN
    func socialLogin(parameters: [String: Any],success: @escaping (Int, LoginResponse?) -> (), failure: @escaping (String) -> ()){
        APIManager.shared.requestAPIWithParameters(method: .post, urlString: socialLoginURL, parameters: parameters) { (statusCode, response) in
            success(statusCode,response.loginResponse)
        } failure: { (error) in
            failure(error)
        }
    }
    
    //MARK: - User Data
    func userData(success: @escaping (Int, LoginResponse?) -> (), failure: @escaping (String) -> ()) {
        APIManager.shared.requestAPIWithGetMethod(method: .get, urlString: userURL) { statusCode, response in
            success(statusCode, response.loginResponse)
        } failure: { statusCode, error in
            failure(error)
        }
    }
    
    //MARK: - Logout
    func logout(parameters: [String: Any],success: @escaping (Int, Response?) -> (), failure: @escaping (String) -> ()){
        APIManager.shared.requestAPIWithParameters(method: .post, urlString: logoutURL, parameters: parameters) { (statusCode, response) in
            success(statusCode,response)
        } failure: { (error) in
            failure(error)
        }
    }
    
    //MARK: - Delete Account
    func deleteAccount(parameters: [String: Any],success: @escaping (Int, Response?) -> (), failure: @escaping (String) -> ()){
        APIManager.shared.requestAPIWithParameters(method: .delete, urlString: deleteUserURL, parameters: parameters) { (statusCode, response) in
            success(statusCode,response)
        } failure: { (error) in
            failure(error)
        }
    }
    
    //MARK: - Update User
    func updateUser(parameters: [String: Any],success: @escaping (Int, LoginResponse?) -> (), failure: @escaping (String) -> ()){
        APIManager.shared.requestAPIWithParameters(method: .put, urlString: updateUserURL, parameters: parameters) { (statusCode, response) in
            success(statusCode,response.loginResponse)
        } failure: { (error) in
            failure(error)
        }
    }
}
