//
//  ResponseModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 12/08/25.
//

import Foundation
import ObjectMapper

class LoginResponse: Mappable {

    var id: Int?
    var uid: String?
    var language: String?
    var role: String?
    var email: String?
    var verifiedAt:NSNumber?
    var fullName:String?
    var profilePic:String?
    var age:Int?
    var isNotificationOn:Bool?
    var isBlocked:Bool?
    var isFirstTimeUser:Bool?
    var isSocialLoggedIn:Bool?
    var providerType:String?
    var subscriptionExpireAt:NSNumber?
    var gender:OptionsResponse?
    var createdAt:NSNumber?
    var isProfileCompleted:Bool?
    var authentication: Authentication?
    
    required init?(map: Map){
    }

    func mapping(map: Map) {
        id <- map["id"]
        uid <- map["uid"]
        language <- map["language"]
        role <- map["role"]
        email <- map["email"]
        verifiedAt <- map["verifiedAt"]
        fullName <- map["fullName"]
        profilePic <- map["profilePic"]
        age <- map["age"]
        isNotificationOn <- map["isNotificationOn"]
        isBlocked <- map["isBlocked"]
        isFirstTimeUser <- map["isFirstTimeUser"]
        isSocialLoggedIn <- map["isSocialLoggedIn"]
        providerType <- map["providerType"]
        subscriptionExpireAt <- map["subscriptionExpireAt"]
        gender <- map["gender"]
        createdAt <- map["createdAt"]
        isProfileCompleted <- map["isProfileCompleted"]
        authentication <- map["authentication"]
    }
}

class Authentication: Mappable {
    
    var accessToken: String?
    var refreshToken: String?
    var expiresAt: Int?
    
    required init?(map: Map){
    }
    
    func mapping(map: Map) {
        accessToken <- map["accessToken"]
        refreshToken <- map["refreshToken"]
        expiresAt <- map["expiresAt"]
    }
}

class QuestionnairesResponse:Mappable{
    var id:Int?
    var text:String?
    var questionType:String?
    var questionOptionType:String?
    var createdAt:NSNumber?
    var options:[OptionsResponse]?
    
    required init?(map: ObjectMapper.Map) {}
    
    func mapping(map: ObjectMapper.Map) {
        self.id <- map["id"]
        self.text <- map["text"]
        self.questionType <- map["questionType"]
        self.questionOptionType <- map["questionOptionType"]
        self.createdAt <- map["createdAt"]
        self.options <- map["options"]
        
        if let qType = self.questionType {
            self.options?.forEach { $0.questionType = qType }
        }
    }
}


class OptionsResponse: Mappable, Equatable, Hashable {
    var id: Int?
    var text: String?
    var subText: String?
    var imageUrl: String?
    var questionType: String?
    var createdAt: NSNumber?

    required init?(map: ObjectMapper.Map) {}

    func mapping(map: ObjectMapper.Map) {
        self.id          <- map["id"]
        self.text        <- map["text"]
        self.subText     <- map["subText"]
        self.imageUrl    <- map["imageUrl"]
        self.questionType <- map["questionType"]
        self.createdAt   <- map["createdAt"]
    }

    // MARK: - Equatable
    static func == (lhs: OptionsResponse, rhs: OptionsResponse) -> Bool {
        return lhs.id == rhs.id
    }

    // MARK: - Hashable
    func hash(into hasher: inout Hasher) {
        hasher.combine(id ?? -1) // use -1 as fallback if id is nil
    }
}

class DeleteAccountReasonResponse:Mappable,Equatable,Hashable{
    var id:Int?
    var reason:String?
    var type:String?
    var createdAt:NSNumber?
    
    required init?(map: Map){
    }
    
    func mapping(map: Map) {
        id <- map["id"]
        reason <- map["reason"]
        type <- map["type"]
        createdAt <- map["createdAt"]
    }
    
    // MARK: - Equatable
    static func == (lhs: DeleteAccountReasonResponse, rhs: DeleteAccountReasonResponse) -> Bool {
        return lhs.id == rhs.id
    }
    
    // MARK: - Hashable
    func hash(into hasher: inout Hasher) {
        hasher.combine(id ?? -1) // use -1 as fallback if id is nil
    }
}

class AWSTokenResponse: Mappable{
    var token: String?
    var identityId: String?
    
    required init?(map: ObjectMapper.Map) {
    }
    
    func mapping(map: ObjectMapper.Map) {
        token <- map["token"]
        identityId <- map["identityId"]
    }
}

class AIStylistFilterResponse:Mappable{
    var id:Int?
    var title:String?
    var questionType:String?
    var aiStylistFilterOptions:[AIStylistFilterOptionsResponse]?
    
    required init?(map: ObjectMapper.Map) {
    }
    
    func mapping(map: ObjectMapper.Map) {
        id <- map["id"]
        title <- map["title"]
        questionType <- map["questionType"]
        aiStylistFilterOptions <- map["aiStylistFilterOptions"]
    }
}

class AIStylistFilterOptionsResponse:Mappable{
    var id:Int?
    var title:Any?
    var colorCode:String?
    var createdAt:Int?
    
    required init?(map: ObjectMapper.Map) {
    }
    
    func mapping(map: ObjectMapper.Map) {
        id <- map["id"]
        title <- map["title"]
        colorCode <- map["colorCode"]
        createdAt <- map["createdAt"]
    }
}

class AIStylistResponse:Mappable{
    var shoppingResult:AIStylistProductResponse?
    var trendingProducts:[AIStylistProductResponse]?
    var shoppingFilterResult:[AIStylistProductResponse]?
    var count:Int?
    
    required init?(map: ObjectMapper.Map) {
    }
    
    func mapping(map: ObjectMapper.Map) {
        shoppingResult <- map["shoppingResult"]
        trendingProducts <- map["trendingProducts"]
        shoppingFilterResult <- map["shoppingResult"]
        count <- map["count"]
    }
}


class AIStylistProductResponse: Mappable,Equatable,Identifiable {
    var id: String {
        productId ?? UUID().uuidString
    }
    var position: Int?
    var title: String?
    var productLink: String?
    var productId: String?
    var serpapiProductApi: String?
    var immersiveProductPageToken: String?
    var serpapiImmersiveProductApi: String?
    var source: String?
    var sourceIcon: String?
    var price: String?
    var extractedPrice: Double?
    var rating: Double?
    var thumbnail: String?
    var serpapiThumbnail: String?
    var tag:String?
    var extensions:[String]?
    var delivery: String?
    
    required init?(map: ObjectMapper.Map) { }
    
    func mapping(map: ObjectMapper.Map) {
        position <- map["position"]
        title <- map["title"]
        productLink <- map["productLink"]
        productId <- map["productId"]
        serpapiProductApi <- map["serpapiProductApi"]
        immersiveProductPageToken <- map["immersiveProductPageToken"]
        serpapiImmersiveProductApi <- map["serpapiImmersiveProductApi"]
        source <- map["source"]
        sourceIcon <- map["sourceIcon"]
        price <- map["price"]
        extractedPrice <- map["extractedPrice"]
        rating <- map["rating"]
        thumbnail <- map["thumbnail"]
        serpapiThumbnail <- map["serpapiThumbnail"]
        tag <- map["tag"]
        extensions <- map["extensions"]
        delivery <- map["delivery"]
    }
    
    // MARK: - Equatable
    static func == (lhs: AIStylistProductResponse, rhs: AIStylistProductResponse) -> Bool {
        return lhs.id == rhs.id
    }

}
