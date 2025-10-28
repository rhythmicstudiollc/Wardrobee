//
//  AWSService.swift
//  Cove
//
//  Created by Jain Sejal on 07/12/24.
//

import Foundation

class AWSService{
    static let shared = { AWSService() }()
    
    //MARK: - GET AWS TOKEN
    func getAWSToken(success: @escaping (Int, AWSTokenResponse?) -> (), failure: @escaping (String) -> ()) {
        APIManager.shared.requestAPIWithGetMethod(method: .get, urlString: awsTokenURL) { statusCode, response in
            success(statusCode, response.awsTokenResponse)
        } failure: { statusCode, error in
            failure(error)
        }
    }
    
    //MARK: - STORE URL TEMPORARILY
    func storeImageTemporarily(parameters: [String: Any], success: @escaping (Int, Response) -> (), failure: @escaping (String) -> ()) {
        APIManager.shared.requestAPIWithParameters(method: .post, urlString: tempStoreURL, parameters: parameters) { statusCode, response in
            success(statusCode, response)
        } failure: { error in
            failure(error)
        }
    }
}
