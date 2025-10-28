//
//  APIManager.swift
//  upBeat
//
//  Created by iroid on 27/04/21.
//

import Foundation
import Alamofire
import AlamofireObjectMapper

class APIManager {
    static let shared = {
        APIManager(baseURL: serverURL)
    }()
    
    var baseURL: URL?
    
    required init(baseURL: String) {
        self.baseURL = URL(string: baseURL)
    }
    
    func getHeaderWithoutKey() ->  HTTPHeaders {
        var headerDic: HTTPHeaders = [:]
        headerDic = [
            "Accept": "application/json",
            "Content-Type": "application/json"
        ]
        return headerDic
    }
    
    
    func getHeaderKey(urlString:String) -> HTTPHeaders {
        var headerDic: HTTPHeaders = [:]
        let language = Utility.getSaveLanguage()
        if Utility.getUserData() == nil{
            headerDic = [
                "Accept": "application/json",
                "Content-Type": "application/json",
                "Accept-Language": "\(language ?? "")",
                "Timezone": NSTimeZone.local.identifier,
                "Device-Type": "iOS"
            ]
        }else{
            if let accessToken = Utility.getAccessToken(){
                headerDic = [
                    "Authorization":"Bearer "+accessToken,
                    "Accept": "application/json",
                    "Content-Type": "application/json",
                    "Accept-Language": "\(language ?? "")",
                    "Timezone": NSTimeZone.local.identifier,
                    "Device-Type": "iOS"
                ]
            }else{
                headerDic = [
                    "Accept": "application/json",
                    "Device-Type": "iOS"
                ]
            }
        }
        return headerDic
    }
    
    //MARK:- Login / Registration
    func requestAPIWithParameters(method: HTTPMethod,urlString: String,parameters: [String:Any],success: @escaping(Int,Response) -> (),failure : @escaping(String) -> ()){
        if isAppInTestMode {
            print("url ----> ", urlString)
            print("headers ----> ", getHeaderKey(urlString: urlString))
        }
        Alamofire.request(urlString, method: method, parameters: parameters, encoding: JSONEncoding.default, headers: getHeaderKey(urlString: urlString)).responseObject { (response: DataResponse<Response>) in
            print(urlString)
            switch response.result{
            case .success(let value):
                guard let statusCode = response.response?.statusCode else {
                    failure(value.error ?? "")
                    return
                }
                if (200..<300).contains(statusCode){
                    success(statusCode,value)
                    print(value)
                }else if statusCode == 401{
                    Utility.removeUserData()
                }else{
                    if let error = value.error  {
                        failure(error)
                    }
                }
                break
            case .failure(let error):
                failure(error.localizedDescription)
                break
            }
        }
    }
    
    
    func requestAPIWithGetMethod(method: HTTPMethod,urlString: String,success: @escaping(Int,Response) -> (),failure : @escaping(Int,String) -> ()){
        if isAppInTestMode {
            print("url ----> ", urlString)
            print("headers ----> ", getHeaderKey(urlString: urlString))
        }
        Alamofire.request(urlString, method: method, parameters: nil, encoding: JSONEncoding.default, headers: getHeaderKey(urlString: urlString)).responseObject { (response: DataResponse<Response>) in
            print(urlString)
            switch response.result{
            case .success(let value):
                guard let statusCode = response.response?.statusCode else {
                    failure(response.response?.statusCode ?? 0, value.error ?? "")
                    return
                }
                let url = response.response!.url?.absoluteString
                if (200..<300).contains(statusCode){
                    success(statusCode,value)
                }else if statusCode == 401{
                    Utility.removeUserData()
                }
                else if(statusCode == 409 && (url!.contains("events/join-unjoin-event")))
                {
                    success(statusCode,value)
                }
                else{
                    if let error = value.error  {
                        failure(statusCode,error)
                    }
                }
                break
            case .failure(let error):
                failure(0,error.localizedDescription)
                break
            }
        }
    }
    
    func requestWithUploadMultipleImages(urlString: String, imageParameterName: String, images: Data?, parameters: [String: Any], uploadProgress: @escaping(_ val: Double) -> (), success: @escaping(Int, Response) -> (), failure: @escaping(String) -> ()){
        if isAppInTestMode {
            print("url ----> ", urlString)
            print("headers ----> ", getHeaderKey(urlString: urlString))
        }
        Alamofire.upload(multipartFormData: { (multipartformdata) in
            if let image = images {
                if image.count > 0{
                    multipartformdata.append(image, withName: imageParameterName,fileName: getFileName()+JPG_TYPE, mimeType: "image/jpg")
                }
            }
            
            for(key, value) in parameters {
                
                multipartformdata.append((value as AnyObject).data(using: String.Encoding.utf8.rawValue)!, withName: key)
            }
            
        }, to: urlString,method: .put ,headers:getHeaderKey(urlString: urlString)){(result) in
            switch result{
            case .success(let upload, _, _):
                upload.uploadProgress { (progress) in
                    uploadProgress(progress.fractionCompleted)
                }
                
                upload.responseObject { (response: DataResponse<Response>) in
                    switch response.result {
                        
                    case .success(let value):
                        guard let statuscode = response.response?.statusCode else {
                            failure(value.error ?? "")
                            return
                        }
                        if (200..<300).contains(statuscode){
                            success(statuscode,value)
                        }else if statuscode == 401{
                            Utility.removeUserData()
                        }else{
                            failure(value.error ?? "")
                        }
                        break
                    case .failure(let error):
                        failure(error.localizedDescription)
                        break
                    }
                }
                
            case .failure(let error):
                failure(error.localizedDescription)
            }
            
        }
    }
    
    
    func requestWithMultipleImage(method: HTTPMethod,urlString: String,images: [SelectedFileData]?, parameters: [String: Any], uploadProgress: @escaping(_ val: Double) -> (), success: @escaping(Int, Response) -> (), failure: @escaping(String) -> ()){
        if isAppInTestMode {
            print("url ----> ", urlString)
            print("headers ----> ", getHeaderKey(urlString: urlString))
        }
        Alamofire.upload(multipartFormData: { (multipartformdata) in
            if let imageArray = images {
                if imageArray.count > 0 {
                    for file in imageArray {
                        if file.isImage != nil && file.isImage == true  && file.fileData != nil{
                            multipartformdata.append(file.fileData!, withName: file.parameterName!,fileName: file.imageName ?? getFileName()+JPG_TYPE, mimeType: "image/jpg")
                        }else{
                            if file.fileData != nil{
                                multipartformdata.append(file.fileData!, withName: file.parameterName!,fileName: getFileName()+PDF_TYPE, mimeType: "application/pdf")
                            }
                        }
                    }
                }
            }
            
            for(key, value) in parameters {
                
                multipartformdata.append((value as AnyObject).data(using: String.Encoding.utf8.rawValue)!, withName: key)
            }
            
        }, to: urlString,method: method ,headers:getHeaderKey(urlString: urlString)){(result) in
            switch result{
            case .success(let upload, _, _):
                upload.uploadProgress { (progress) in
                    uploadProgress(progress.fractionCompleted)
                }
                
                upload.responseObject { (response: DataResponse<Response>) in
                    switch response.result {
                        
                    case .success(let value):
                        guard let statuscode = response.response?.statusCode else {
                            failure(value.message ?? "")
                            return
                        }
                        if (200..<300).contains(statuscode){
                            success(statuscode,value)
                        }else if statuscode == 401{
                            Utility.removeUserData()
                        }else{
                            failure(value.message ?? "")
                        }
                        break
                    case .failure(let error):
                        failure(error.localizedDescription)
                        break
                    }
                }
                
            case .failure(let error):
                failure(error.localizedDescription)
            }
            
        }
    }
    
    func requestWithImage(urlString : String, method: HTTPMethod = .post, imageParameterName : String,images : Data?, videoParameterName: String, videoData : Data?, audioParameterName : String, audioData : Data?, bgThumbnailParameter : String, bgThumbImage : Data?, videoPreviewParameter : String, videoPreview : Data?, parameters : [String:Any],success : @escaping(Int,Response) -> (),failure : @escaping(String) -> ()){
        if isAppInTestMode {
            print("url ----> ", urlString)
            print("headers ----> ", getHeaderKey(urlString: urlString))
        }
        Alamofire.upload(multipartFormData:{(multipartFormData) in
            if let image = images{
                multipartFormData.append(image, withName: imageParameterName,fileName: getFileName()+".jpg", mimeType: "image/jpg")
            }
            if let video = videoData{
                //                do {
                //                    let data = try Data(contentsOf: video, options: .mappedIfSafe)
                //                    print(data)
                multipartFormData.append(video, withName: videoParameterName, fileName: getFileName()+".mp4", mimeType: "video/mp4")
                //                } catch  {
                //                }
                if let thumbImage = bgThumbImage{
                    multipartFormData.append(thumbImage, withName: bgThumbnailParameter,fileName: getFileName()+".jpg", mimeType: "image/jpg")
                }
                
                if let videoPreviewGIF = videoPreview {
                    multipartFormData.append(videoPreviewGIF, withName: videoPreviewParameter,fileName: getFileName()+".gif", mimeType: "image/gif")
                }
            }
            if let audio = audioData{
                //                do {
                //                    let data = try Data(contentsOf: audio)
                //                    print(data)
                multipartFormData.append(audio, withName: audioParameterName, fileName: getFileName()+".mp3", mimeType: "audio/m4a")
                //                } catch  {
                //                }
            }
            for (key, value) in parameters {
                multipartFormData.append((value as AnyObject).data(using: String.Encoding.utf8.rawValue)!, withName: key)
            }
            
            print("Multipart form data parameters", parameters)
            
        }, to:urlString,method: method,headers:getHeaderKey(urlString: urlString)){ (result) in
            switch result {
            case .success(let upload, _, _):
                
                upload.uploadProgress(closure: { (progress) in
                    print("Upload Progress: \(progress.fractionCompleted)")
                })
                
                upload.responseObject { (response: DataResponse<Response>) in
                    switch response.result{
                    case .success(let value):
                        guard let statusCode = response.response?.statusCode else {
                            failure(value.message ?? "")
                            return
                        }
                        
                        debugPrint("response ----> ", response.result.value?.toJSON() as Any)
                        
                        if (200..<300).contains(statusCode) {
                            success(statusCode,value)
                        }
                        else if statusCode == 401 {
                            Utility.removeUserData()
                        }
                        else if statusCode == 402 {
                            failure(value.message ?? "")
                        }
                        else {
                            failure(value.message ?? "")
                        }
                        break
                    case .failure(let error):
                        failure(error.localizedDescription)
                        break
                    }
                    
                }
            case .failure(let error):
                failure(error.localizedDescription)
            }
        }
    }
    
    func requestWithImages(urlString : String,method: HTTPMethod = .post,imagePararmeterName: String,imageData: Data?, imagesParameterName : String,images : [Data]?,videoParameterName: String, videoData : [Data]?, parameters : [String:Any],success : @escaping(Int,Response) -> (),failure : @escaping(String) -> ()){
       
            print("url ----> ", urlString)
            print("parameters ----> ", parameters)
            
        Alamofire.upload(multipartFormData:{(multipartFormData) in
            if let imgData = imageData{
                multipartFormData.append(imgData, withName: imagePararmeterName,fileName: "\(UUID().uuidString)"+".jpg", mimeType: "image/jpg")
            }
            if let imagesArr = images{
                for i in imagesArr{
                    multipartFormData.append(i, withName: imagesParameterName,fileName: "\(UUID().uuidString)"+".jpg", mimeType: "image/jpg")
                }
            }
            
            
            if let videoArr = videoData{
                for i in videoArr{
                    multipartFormData.append(i, withName: videoParameterName, fileName: getFileName()+".mp4", mimeType: "video/mp4")
                }
            }
            
            for (key, value) in parameters {
                print("Key: \(key) Value: \(value)")
                multipartFormData.append((value as AnyObject).data(using: String.Encoding.utf8.rawValue)!, withName: key)
            }
            
            print("Multipart form data parameters", parameters)
            
        }, to:urlString,method: method,headers:getHeaderKey(urlString: urlString)){ (result) in
            switch result {
            case .success(let upload, _, _):
                
                upload.uploadProgress(closure: { (progress) in
                    print("Upload Progress: \(progress.fractionCompleted)")
                })
                
                upload.responseObject { (response: DataResponse<Response>) in
                    switch response.result{
                    case .success(let value):
                        guard let statusCode = response.response?.statusCode else {
                            failure(value.message ?? "")
                            return
                        }

                        print("response ----> ", response.result.value?.toJSON() as Any)
                        
                        if (200..<300).contains(statusCode) {
                            success(statusCode,value)
                        }
                        else if statusCode == 401 {
                            Utility.removeUserData()
                        }
                        else {
                            failure(value.message ?? "")
                        }
                        break
                    case .failure(let error):
                        failure(error.localizedDescription)
                        break
                    }
                    
                }
            case .failure(let error):
                failure(error.localizedDescription)
            }
        }
    }
}

