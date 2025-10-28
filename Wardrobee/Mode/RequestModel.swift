//
//  RequestModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 16/07/25.
//

import Foundation
import ObjectMapper

class OnboardingOptionRequest:Mappable{
    var title:String?
    var subTitle:String?
    var emoji:String?
    
    internal init(title: String? = nil, subTitle: String? = nil, emoji: String? = nil) {
        self.title = title
        self.subTitle = subTitle
        self.emoji = emoji
    }
    
    required init?(map: ObjectMapper.Map) {
        
    }
    
    func mapping(map: ObjectMapper.Map) {
        self.title <- map["title"]
        self.subTitle <- map["subTitle"]
        self.emoji <- map["emoji"]
    }
}


class SelectedFileData: Mappable,Codable{
    var isImage: Bool?
    var fileExtension: String?
    var fileData: Data?
    var parameterName: String?
    var imageURL:String?
    var imageName:String?
    
    init(fileExtension: String? = nil,fileData: Data? = nil, parameterName: String? = nil,isImage: Bool? = nil,imageURL:String? = nil,imageName:String? = nil,startDateTime:String? = nil,interval:String? = nil,workingHours:String? = nil) {
        self.fileData = fileData
        self.fileExtension = fileExtension
        self.parameterName = parameterName
        self.isImage = isImage
        self.imageURL = imageURL
        self.imageName = imageName
    }
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        fileExtension <- map["fileExtension"]
        fileData <- map["fileData"]
        parameterName <- map["parameterName"]
        isImage <- map["isImage"]
        imageURL <- map["imageURL"]
        imageName <- map["imageName"]
    }
    
}

class FeaturesListRequest:Mappable{
    var icon:String?
    var text:String?
    
    init(icon: String? = nil,text: String? = nil) {
        self.icon = icon
        self.text = text
    }
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        icon <- map["icon"]
        text <- map["text"]
    }
}


class ReasonListRequest:Mappable, Equatable{
    var text:String?
    
    init(text: String? = nil) {
        self.text = text
    }
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        text <- map["text"]
    }
    
    // MARK: - Equatable
    static func == (lhs: ReasonListRequest, rhs: ReasonListRequest) -> Bool {
        return lhs.text == rhs.text
    }
}

class SocialLoginRequest:Mappable{
    var providerType:String?
    var token:String?
    var email:String?
    var fullName:String?
    var isProfileCompleted:Bool?
    var selectedOptions:[SelectedOptionsRequest]?
    
    internal init(providerType: String? = nil, token: String? = nil, email: String? = nil, fullName: String? = nil, isProfileCompleted:Bool? = nil, selectedOptions:[SelectedOptionsRequest]? = nil) {
        self.providerType = providerType
        self.token = token
        self.email = email
        self.fullName = fullName
        self.isProfileCompleted = isProfileCompleted
        self.selectedOptions = selectedOptions
    }
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        providerType <- map["providerType"]
        token <- map["token"]
        email <- map["email"]
        fullName <- map["fullName"]
        isProfileCompleted <- map["isProfileCompleted"]
        selectedOptions <- map["selectedOptions"]
    }
}

class LogoutRequest:Mappable{
    var deviceId:String?
    
    internal init(deviceId: String? = nil) {
        self.deviceId = deviceId
    }
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        deviceId <- map["deviceId"]
    }
}

class DeleteAccount:Mappable{
    var reason:String?
    
    internal init(reason: String? = nil) {
        self.reason = reason
    }
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        reason <- map["reason"]
    }
}

class UpdateUserRequest:Mappable{
    var fullName:String?
    var profilePic:String?
    var isProfileCompleted:Bool?
    var selectedOptions:[SelectedOptionsRequest]?
    
    internal init(fullName: String? = nil,profilePic: String? = nil, isProfileCompleted:Bool? = nil, selectedOptions:[SelectedOptionsRequest]? = nil) {
        self.fullName = fullName
        self.profilePic = profilePic
        self.isProfileCompleted = isProfileCompleted
        self.selectedOptions = selectedOptions
    }
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        fullName <- map["fullName"]
        profilePic <- map["profilePic"]
        isProfileCompleted <- map["isProfileCompleted"]
        selectedOptions <- map["selectedOptions"]
    }
}

class PathRequest: Mappable {
    var path: String?
    
    init(path: String?) {
        self.path = path
    }
        
    required init?(map: ObjectMapper.Map) {
    }
    
    func mapping(map: ObjectMapper.Map) {
        path <- map["path"]
    }
}

class SelectedOptionsRequest:Mappable{
    var questionId:Int?
    var optionId:Int?
    var questionType:String?
    var optionText:String?
    
    init(questionId: Int? = nil,optionId:Int? = nil,questionType:String? = nil,optionText:String? = nil) {
        self.questionId = questionId
        self.optionId = optionId
        self.questionType = questionType
        self.optionText = optionText
    }
    
    required init?(map: ObjectMapper.Map) {
    }
    
    func mapping(map: ObjectMapper.Map) {
        questionId <- map["questionId"]
        optionId <- map["optionId"]
        questionType <- map["questionType"]
        optionText <- map["optionText"]
    }
}

class AIStylistRequest:Mappable{
    var selectedOptions:[SelectedOptionsRequest]?
    
    init(selectedOptions: [SelectedOptionsRequest]? = nil) {
        self.selectedOptions = selectedOptions
    }
    
    required init?(map: ObjectMapper.Map) {
    }
    
    func mapping(map: ObjectMapper.Map) {
        selectedOptions <- map["selectedOptions"]
    }
}
