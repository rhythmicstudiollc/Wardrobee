//
//  InspoService.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 24/09/25.
//

import Foundation

class InspoService {
    static let shared = {InspoService()}()
    
    //MARK: - AI Stylist
    func aiStylist(url:String,parameters: [String: Any],success: @escaping (Int, Response?) -> (), failure: @escaping (String) -> ()){
        APIManager.shared.requestAPIWithParameters(method: .post, urlString: url, parameters: parameters) { (statusCode, response) in
            success(statusCode,response)
        } failure: { (error) in
            failure(error)
        }
    }
    
    //MARK: - AI Stylist Filter
    func aiStylistFilter(url: String, success: @escaping (Int, [AIStylistFilterResponse]?) -> (), failure: @escaping (String) -> ()) {
        if let res = CacheObject.aiStylistFilterResponse{
            success(200,res)
        }else{
            APIManager.shared.requestAPIWithGetMethod(method: .get, urlString: url) { statusCode, response in
                success(statusCode, response.aiStylistFilterResponse)
            } failure: { statusCode, error in
                failure(error)
            }
        }
    }
}
