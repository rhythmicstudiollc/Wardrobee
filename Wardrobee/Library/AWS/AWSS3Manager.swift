//
//  AWSS3Manager.swift
//  SportCoach
//
//  Created by iroid on 16/01/21.
//

import Foundation
import AWSS3
import Alamofire

typealias progressBlocks = (_ progress: Double,_ transferId: String,_ videoURL: URL) -> Void //2
typealias progressBlock = (_ progress: Double,_ transferId: String) -> Void //2
typealias completionBlock = (_ response: Any?, _ error: Error?) -> Void //3
typealias alamofireDownloadProgressBlock = (_ progress: Double,_ downloadRequest: Alamofire.Request?) -> Void //2

class AWSS3Manager {
    static let shared = AWSS3Manager() // 4
    var currentTask : AWSS3TransferUtilityMultiPartUploadTask?
    
    private init () { }
    
    //MARK: - Upload image using UIImage object
    func uploadImage(imageURL: URL,bucketName: String, keyName: String, progress: progressBlock?, completion: completionBlock?) {
        self.uploadfile(fileUrl: imageURL, fileName: imageURL.lastPathComponent,keyName: keyName,bucketName: bucketName, contenType: "image", progress: progress, completion: completion)
    }
    
    //MARK: - UPLOAD IMAGE BY MODULE
    func uploadImageToModule(imageURL: URL,bucketName: String, keyName: String,moduleName: String, progress: progressBlock?, completion: completionBlock?) {
        let fileName = self.getUniqueImageFileName(fileUrl: imageURL,moduleName: moduleName)
        self.uploadfile(fileUrl: imageURL, fileName: fileName,keyName: keyName,bucketName: bucketName, contenType: "image", progress: progress, completion: completion)
    }
    
    //MARK: - Upload video from local path url
    func uploadVideo(videoURL: URL, bucketName: String, keyName: String, videoName: String? = nil, progress: progressBlock?, completion: completionBlock?) {
        self.uploadfile(fileUrl: videoURL, fileName: videoURL.lastPathComponent, keyName: keyName, bucketName: bucketName, contenType: "video/mp4", progress: progress, completion: completion)
    }
    
    //MARK: - Upload auido from local path url
    func uploadAudio(audioURL: URL,bucketName: String, keyName: String,moduleName: String, progress: progressBlock?, completion: completionBlock?) {
        let fileName = self.getUniqueAudioFileName(fileUrl: audioURL, moduleName: moduleName)
        self.uploadfile(fileUrl: audioURL, fileName: fileName,keyName: keyName,bucketName: bucketName, contenType: "audio", progress: progress, completion: completion)
    }
    
    //MARK: - Upload Updated JSON from local path url
    func uploadUpdatedJSON(fileName:String,jsonURL: URL,bucketName: String, keyName: String,moduleName: String, progress: progressBlock?, completion: completionBlock?) {
        self.uploadfile(fileUrl: jsonURL, fileName: fileName,keyName: keyName,bucketName: bucketName, contenType: "application/json", progress: progress, completion: completion)
    }
    
    //MARK: - UPLOAD MEDIA IMAGE BY MODULE
    func uploadMediaImage(imageURL: URL,bucketName: String, keyName: String,moduleName: String, progress: progressBlock?, completion: completionBlock?){
        let fileName = self.getUniqueImageFileName(fileUrl: imageURL, moduleName: moduleName)
        self.uploadfile(fileUrl: imageURL, fileName: fileName,keyName: keyName,bucketName: bucketName, contenType: "image/jpeg", progress: progress, completion: completion)
    }
    
    //MARK: - Upload files like Text, Zip, etc from local path url
    func uploadOtherFile(fileURL: URL,bucketName: String, keyName: String, conentType: String,moduleName: String, progress: progressBlock?, completion: completionBlock?) {
        let fileName = self.getUniqueFileName(fileUrl: fileURL,moduleName: moduleName)
        self.uploadfile(fileUrl: fileURL, fileName: fileName,keyName: keyName,bucketName: bucketName, contenType: conentType, progress: progress, completion: completion)
    }
    
    //MARK: - Get unique Image file name
    func getUniqueImageFileName(fileUrl: URL,moduleName: String) -> String {
        //FIXME:- SET EXTENSION .MOV to .mp4 because issue when select video from device
        //        let ext = (URL(fileURLWithPath: fileUrl.absoluteString).pathExtension)
        let strExt: String = ".jpg"//(ext  == "MOV" || ext  == "mov") ? ".mp4" : "."+ext
        return "\(moduleName)/\(Utility.currentUserId())/"+(fileUrl.absoluteString.fileName() + (strExt))
    }
    
    func getUniqueAudioFileName(fileUrl: URL,moduleName: String) -> String {
        //FIXME:- SET EXTENSION .MOV to .mp4 because issue when select video from device
        //        let ext = (URL(fileURLWithPath: fileUrl.absoluteString).pathExtension)
        let strExt: String = ".mp3"//(ext  == "MOV" || ext  == "mov") ? ".mp4" : "."+ext
        return "/\(Utility.currentUserId())/"+(/*fileUrl.absoluteString.fileName()*/self.getDateForFileName() + (strExt))
    }
    
    //MARK:- Get unique file name
    func getUniqueFileName(fileUrl: URL,moduleName: String) -> String {
        //FIXME:- SET EXTENSION .MOV to .mp4 because issue when select video from device
        let ext = (URL(fileURLWithPath: fileUrl.absoluteString).pathExtension)
        let strExt: String = (ext  == "MOV" || ext  == "mov") ? ".mp4" : "."+ext
        return "\(Utility.currentUserId())/\(moduleName)/"+(fileUrl.absoluteString.fileName() + (strExt))
    }
    
    //MARK:- AWS file upload
    // fileUrl :  file local path url
    // fileName : name of file, like "myimage.jpeg" "video.mov"
    // contenType: file MIME type
    // progress: file upload progress, value from 0 to 1, 1 for 100% complete
    // completion: completion block when uplaoding is finish, you will get S3 url of upload file here
    private func uploadfile(fileUrl: URL, fileName: String, keyName: String, bucketName: String, contenType: String, progress: progressBlock?, completion: completionBlock?) {
        // Upload progress block
        //FIXME:- START VIDEO UPLOAD MEASURE TIME
        let start = CFAbsoluteTimeGetCurrent()
        var tempTask : AWSS3TransferUtilityMultiPartUploadTask?
        var tempTimer: Timer?
        
        let expression = AWSS3TransferUtilityMultiPartUploadExpression()
        expression.progressBlock = {(task, awsProgress) in
            print("Transfer Id:--",task.transferID)
            tempTask = task
            self.currentTask = task
            guard let uploadProgress = progress else { return }
            DispatchQueue.main.async {
                uploadProgress(awsProgress.fractionCompleted,task.transferID)
            }
        }
        expression.setValue("public-read-write", forRequestHeader: "x-amz-acl")   //4
        expression.setValue("public-read-write", forRequestParameter: "x-amz-acl")
        
        // Completion block
        var completionHandler: AWSS3TransferUtilityMultiPartUploadCompletionHandlerBlock?
        
        completionHandler = { (task, error) -> Void in
            tempTimer?.invalidate()
            DispatchQueue.main.async(execute: { [weak self] in
                
                //FIXME:- MEASURE VIDEO UPLOAD TIME
                if contenType == "video/mp4"{
                    //                    let diff = CFAbsoluteTimeGetCurrent() - start
                    //                    AnalyticsManager.uploadVideoTimeEvent(videoURL: fileUrl, seconds: diff)
                }
                
                if error == nil {
                    let publicURL = AWS_S3_BUCKET_URL+keyName+fileName
                    print("Uploaded to:\(String(describing: publicURL))")
                    if Utility.isInternetAvailable(){
                        if let completionBlock = completion {
                            self?.currentTask = nil
                            completionBlock(publicURL, nil)
                        }
                    }else{
                        if let completionBlock = completion {
                            completionBlock(nil, AWSInternetError(title: "Please check your internet connection"))
                        }
                    }
                } else {
                    if let completionBlock = completion {
                        completionBlock(nil, error)
                    }
                }
            })
        }
        //Look up the transfer utility object from the registry to use for your transfers.
        let transferUtility = AWSS3TransferUtility.s3TransferUtility(forKey: "transfer-utility-with-advanced-options")
        
        // Start uploading using AWSS3TransferUtility
        print("bucket Name :----"+bucketName)
        print("key Name :----"+keyName)
        
        //FIXME:- SOMETIME AWS THROWN ERROR CODE 4 When wrong file path
        let getDocFileURL = Utility.getFileFromDocumentDirectory(fileName: fileUrl.lastPathComponent)
        var videoURL : URL!
        if let localVideoURL = getDocFileURL{
            videoURL = URL(string: localVideoURL)!
        }else{
            videoURL = fileUrl
        }
        
        transferUtility?.uploadUsingMultiPart(fileURL: videoURL, bucket: bucketName, key: keyName+fileName, contentType: contenType, expression: expression, completionHandler: completionHandler).continueWith { [weak self] (task) -> Any? in
            if let error = task.error {
                tempTimer?.invalidate()
                print("error is: \(error.localizedDescription)")
                if let completionBlock = completion {
                    completionBlock(nil, error)
                }
            }
            if let taskResult = task.result {
                // your uploadTask
                self?.currentTask = taskResult
            }
            return nil
        }
    }
    
    //GET SUB FOLDER ON GIVEN PATH
    func getList(path: String,completion: @escaping ([String]?) -> Void) {
        let s3 = AWSS3.s3(forKey: AWS_CONFIGURATION_KEY)
        let listRequest: AWSS3ListObjectsRequest = AWSS3ListObjectsRequest()
        listRequest.bucket = AWS_S3_BUCKET_NAME
        listRequest.prefix = path
        listRequest.delimiter = "/"
        s3.listObjects(listRequest).continueWith { (task) -> AnyObject? in
            var objArr = [String]()
            for object in (task.result?.commonPrefixes)! {
                if let item = object.prefix {
                    objArr.append(item)
                }
            }
            completion(objArr)
            return nil
        }
    }
    
    //GET FILES ON GIVEN PATH
    func getFileList(path: String,completion: @escaping ([String]?) -> Void) {
        let s3 = AWSS3.s3(forKey: AWS_CONFIGURATION_KEY)
        let listRequest: AWSS3ListObjectsRequest = AWSS3ListObjectsRequest()
        listRequest.bucket = AWS_S3_BUCKET_NAME
        listRequest.prefix = path
        s3.listObjects(listRequest).continueWith { (task) -> AnyObject? in
            var objArr = [String]()
            for object in (task.result?.contents)! {
                if let filePath = object.key {
                    objArr.append(filePath)
                }
                print("Object key = \(object.key!)")
            }
            completion(objArr)
            return nil
        }
    }
    
    //MARK:- DELETE FIEL FFROM S3 BUCKET
    func deleteFile(bucketName: String,keyName: String,fileName: String){
        let s3 = AWSS3.default()
        let deleteObjectRequest = AWSS3DeleteObjectRequest()
        deleteObjectRequest?.bucket = bucketName
        deleteObjectRequest?.key = keyName+fileName
        if let obj = deleteObjectRequest{
            s3.deleteObject(obj).continueWith { (task) -> AnyObject? in
                if let error = task.error {
                    print("Error occurred: \(error)")
                    return nil
                }
                print("Deleted successfully.")
                return nil
            }
        }
    }
    
    //MARK:- DELETE FILE FFROM S3 BUCKET
    func deleteFolder(bucketName: String, keyName: String, folderName: String) {
        let s3 = AWSS3.default()
        let destFolder = "user-sound-analysis/\(Utility.currentUserId())/\(folderName)"
        
        let listRequest = AWSS3ListObjectsV2Request()
        listRequest?.bucket = bucketName
        listRequest?.prefix = destFolder
        
        s3.listObjectsV2(listRequest!).continueWith { (task) -> Any? in
            if let error = task.error {
                print("Error listing objects: \(error.localizedDescription)")
                return nil
            }
            
            guard let data = task.result?.contents else {
                print("No objects found")
                return nil
            }
            
            for content in data {
                let sourceKey = content.key
                
                let deleteRequest = AWSS3DeleteObjectRequest()
                deleteRequest?.bucket = bucketName
                deleteRequest?.key = sourceKey
                
                s3.deleteObject(deleteRequest!).continueWith { (task) -> Any? in
                    if let error = task.error {
                        print("Error deleting object: \(error.localizedDescription)")
                    }
                    return nil
                }
            }
            return nil
        }
    }
    
    //MARK:- CANCEL ALL S3 TASK
    func cancelUploadAllTask(){
        let transferUtility = AWSS3TransferUtility.s3TransferUtility(forKey: "transfer-utility-with-advanced-options")
        guard let awsTask = transferUtility?.getUploadTasks() else{
            return
        }
        if let taskArray = awsTask.result {
            for idx in taskArray {
                if let task = idx as? AWSS3TransferUtilityMultiPartUploadTask {
                    task.cancel()
                }
            }
        }
    }
    
    //MARK:- CANCEL SPECIFIC PERFOM TASK BY S3
    func cancelSpecificTask(transferId id: String){
        let transferUtility = AWSS3TransferUtility.s3TransferUtility(forKey: "transfer-utility-with-advanced-options")
        guard let awsTask = transferUtility?.getUploadTasks() else{
            return
        }
        if let taskArray = awsTask.result {
            for idx in taskArray {
                if let task = idx as? AWSS3TransferUtilityMultiPartUploadTask {
                    if task.transferID == id{
                        task.cancel()
                    }
                }
            }
        }
    }
    
    //MARK:- DOWNLOAD VIDEO FROM S3 BUCKET
    func downloadVideo(bucketName: String,keyName: String, progress: progressBlock?, completion: completionBlock?){
        //FIXME:- START VIDEO UPLOAD MEASURE TIME
        let start = CFAbsoluteTimeGetCurrent()
        
        let downloadFilePath = Utility.documentsDirPath().appendingPathComponent(URL(string: keyName)?.lastPathComponent ?? UUID().uuidString + ".mp4")
        let downloadingFileURL = downloadFilePath//URL(fileURLWithPath: downloadFilePath)
        let expression = AWSS3TransferUtilityDownloadExpression()
        expression.progressBlock = {(task, awsProgress) in
            guard let uploadProgress = progress else { return }
            DispatchQueue.main.async {
                uploadProgress(awsProgress.fractionCompleted,task.transferID)
            }
        }
        
        var completionHandler: AWSS3TransferUtilityDownloadCompletionHandlerBlock?
        completionHandler = {(task,location,data,error) -> Void in
            if let error = error {
                NSLog("Failed with error: \(error)")
                if let completion = completion{
                    completion(nil,error)
                }
            }else{
                if let completion = completion{
                    //FIXME:- MEASURE VIDEO UPLOAD TIME
                    completion(downloadingFileURL.absoluteString,nil)
                }
            }
        }
        
        let transferUtility = AWSS3TransferUtility.s3TransferUtility(forKey: "transfer-utility-with-advanced-options")
        transferUtility?.download(to: downloadingFileURL, bucket: bucketName, key: keyName, expression: expression, completionHandler: completionHandler).continueWith { (task) -> AnyObject? in
            if let error = task.error {
                NSLog("Error: %@",error.localizedDescription);
                if let completionBlock = completion {
                    completionBlock(nil, error)
                }
            }
            
            if let _ = task.result {
                NSLog("Download Starting!")
            }
            return nil;
        }
    }
    
    //MARK:- DOWNLOAD IMAGE FROM S3 BUCKET
    func downloadImage(bucketName: String,keyName: String, progress: progressBlock?, completion: completionBlock?){
        //FIXME:- START VIDEO UPLOAD MEASURE TIME
        let start = CFAbsoluteTimeGetCurrent()
        
        let downloadFilePath = Utility.documentsDirPath().appendingPathComponent(URL(string: keyName)?.lastPathComponent ?? UUID().uuidString + ".jpg")
        let downloadingFileURL = downloadFilePath//URL(fileURLWithPath: downloadFilePath)
        let expression = AWSS3TransferUtilityDownloadExpression()
        expression.progressBlock = {(task, awsProgress) in
            guard let uploadProgress = progress else { return }
            DispatchQueue.main.async {
                uploadProgress(awsProgress.fractionCompleted,task.transferID)
            }
        }
        
        var completionHandler: AWSS3TransferUtilityDownloadCompletionHandlerBlock?
        completionHandler = {(task,location,data,error) -> Void in
            if let error = error {
                NSLog("Failed with error: \(error)")
                if let completion = completion{
                    completion(nil,error)
                }
            }else{
                if let completion = completion{
                    //FIXME:- MEASURE VIDEO UPLOAD TIME
                    completion(downloadingFileURL.absoluteString,nil)
                }
            }
        }
        
        let transferUtility = AWSS3TransferUtility.s3TransferUtility(forKey: "transfer-utility-with-advanced-options")
        transferUtility?.download(to: downloadingFileURL, bucket: bucketName, key: keyName, expression: expression, completionHandler: completionHandler).continueWith { (task) -> AnyObject? in
            if let error = task.error {
                NSLog("Error: %@",error.localizedDescription);
                if let completionBlock = completion {
                    completionBlock(nil, error)
                }
            }
            
            if let _ = task.result {
                NSLog("Download Starting!")
            }
            return nil;
        }
    }
    
    func cancelDownloadTask(){
        let transferUtility = AWSS3TransferUtility.s3TransferUtility(forKey: "transfer-utility-with-advanced-options")
        guard let awsTask = transferUtility?.getDownloadTasks() else{
            return
        }
        if let taskArray = awsTask.result {
            for idx in taskArray {
                if let task = idx as? AWSS3TransferUtilityDownloadTask {
                    task.cancel()
                }
            }
        }
    }
    
    func getDateForFileName() -> String{
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.timeZone = .current
        return dateFormatter.string(from: Date())
    }
}

public struct AWSInternetError: LocalizedError {
    public let title: String
    
    init(title: String = "Please check your internet connection") {
        self.title = title
    }
}
struct CustomeFatalError: LocalizedError {
    public let title: String
    
    init(title: String = "Something went wrong") {
        self.title = title
    }
}

//MARK: ALAMOFIRE
extension AWSS3Manager{
    func downloadImageUsingAlamofire(imageURL: String, progress: alamofireDownloadProgressBlock?, completion: completionBlock?){
        //        //FIXME:- START VIDEO UPLOAD MEASURE TIME
        let start = CFAbsoluteTimeGetCurrent()
        //
        let downloadFilePath = Utility.documentsDirPath().appendingPathComponent(URL(string: imageURL)?.lastPathComponent ?? UUID().uuidString + ".jpg")
        let downloadingFileURL = downloadFilePath//URL(fileURLWithPath: downloadFilePath)
        
        let destination: DownloadRequest.DownloadFileDestination = { _, _ in
            return (downloadingFileURL, [.removePreviousFile])
        }
        
        var downloadRequest: Alamofire.Request?
        downloadRequest = Alamofire.download(URL(string: imageURL)!,method: .get, parameters: [:],encoding: JSONEncoding.default,headers: nil,to: destination).downloadProgress(closure: { downloadProgress in
            progress?(downloadProgress.fractionCompleted,downloadRequest)
        }).response(completionHandler: { response in
            if let err = response.error{
                if let completionBlock = completion {
                    completionBlock(nil, err)
                }
            }else if let uploadFileURL = response.destinationURL{
                completion?(uploadFileURL,nil)
            }
        })
    }
    
    func downloadVideoUsingAlamofire(videoURL: String, progress: alamofireDownloadProgressBlock?, completion: completionBlock?){
        //        //FIXME:- START VIDEO UPLOAD MEASURE TIME
        let start = CFAbsoluteTimeGetCurrent()
        //
        let downloadFilePath = Utility.documentsDirPath().appendingPathComponent(URL(string: videoURL)?.lastPathComponent ?? UUID().uuidString + ".mp4")
        let downloadingFileURL = downloadFilePath//URL(fileURLWithPath: downloadFilePath)
        
        let destination: DownloadRequest.DownloadFileDestination = { _, _ in
            return (downloadingFileURL, [.removePreviousFile])
        }
        
        var downloadRequest: Alamofire.Request?
        downloadRequest = Alamofire.download(URL(string: videoURL)!,method: .get, parameters: [:],encoding: JSONEncoding.default,headers: nil,to: destination).downloadProgress(closure: { downloadProgress in
            progress?(downloadProgress.fractionCompleted,downloadRequest)
        }).response(completionHandler: { response in
            if let err = response.error{
                if let completionBlock = completion {
                    completionBlock(nil, err)
                }
            }else if let uploadFileURL = response.destinationURL{
                let diff = CFAbsoluteTimeGetCurrent() - start
                completion?(response.destinationURL,nil)
            }
        })
    }
}
