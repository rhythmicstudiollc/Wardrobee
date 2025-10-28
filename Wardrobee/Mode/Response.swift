//
//  Response.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 12/08/25.
//

import Foundation
import ObjectMapper

class Response : Mappable{
    var error: String?
    var message : String?
    var questionnairesResponse:[QuestionnairesResponse]?
    var aiStylistFilterResponse: [AIStylistFilterResponse]?
    var loginResponse:LoginResponse?
    var deleteAccountReasonResponse:[DeleteAccountReasonResponse]?
    var awsTokenResponse: AWSTokenResponse?
    var aiStylistResponse:AIStylistResponse?
    
    required init?(map: Map){
    }

    func mapping(map: Map) {
        error <- map["message"]
        message <- map["message"]
        questionnairesResponse <- map["data"]
        aiStylistFilterResponse <- map["data"]
        loginResponse <- map["data"]
        deleteAccountReasonResponse <- map["data"]
        awsTokenResponse <- map["data"]
        aiStylistResponse <- map["data"]
    }
}
