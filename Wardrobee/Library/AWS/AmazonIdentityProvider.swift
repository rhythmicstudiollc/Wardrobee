//
//  AmazonIdentityProvider.swift
//  SportCoach
//
//  Created by iroid on 18/11/21.
//

import Foundation
import AWSCore

var cachedLogin : NSDictionary?

final class AmazonIdentityProvider : AWSCognitoCredentialsProviderHelper{
    // Handles getting the login
    override func logins() -> AWSTask<NSDictionary> {
        return getCredentials().continueWith(block: { (credentialTask) -> AWSTask<NSDictionary> in
            guard let credential = credentialTask.result else {
                return AWSTask(result: nil)
            }
            
            self.setCognitoTokenKey(credential: credential)
            
            return AWSTask(result: cachedLogin)
        }) as! AWSTask<NSDictionary>
    }
    
    // Handles getting a token from the server
    override func token() -> AWSTask<NSString> {
        return getCredentials().continueWith(block: { (credentialTask) -> AWSTask<NSString> in
            guard let credential = credentialTask.result else {
                return AWSTask(result: nil)
            }
            
            self.setCognitoTokenKey(credential: credential)
            
            return AWSTask(result: credential.token as NSString)
        }) as! AWSTask<NSString>
    }
    
    // Handles getting the identity id
    override func getIdentityId() -> AWSTask<NSString> {
        
        return getCredentials().continueWith(block: { (credentialTask) -> AWSTask<NSString> in
            guard let credential = credentialTask.result else {
                return AWSTask(result: nil)
            }
            
            self.setCognitoTokenKey(credential: credential)
            
            return AWSTask(result: credential.identityId as NSString)
        }) as! AWSTask<NSString>
    }
    
    //This method is used to AWS Token set
    func setCognitoTokenKey(credential : AmazonCognitoCredential){
        let login: NSDictionary = ["cognito-identity.amazonaws.com": credential.token]
        cachedLogin = login
        self.identityId = credential.identityId
    }
    
    // Gets credentials from server
    func getCredentials() -> AWSTask<AmazonCognitoCredential> {
        let tokenRequest = AWSTaskCompletionSource<AmazonCognitoCredential>()
        getAwsToken { (isSuccess, error, credentials) in
            if isSuccess
            {
                tokenRequest.set(result: credentials)
            }
            else
            {
                tokenRequest.set(error: error!)
            }
        }
        return tokenRequest.task
    }
    
    typealias CompletionBlock = (_ success:Bool,_ errorMassage:Error?,_ responce:AmazonCognitoCredential?) -> Void
    
    func getAwsToken(complitionBlock : @escaping CompletionBlock)  {
        //Our server token code
        AWSService.shared.getAWSToken { (statusCode, response) in
            complitionBlock(true,nil,AmazonCognitoCredential(token: (response?.token ?? "") as String, identityId: response?.identityId ?? ""))
        } failure: { (error) in
            print(error)
        }
    }
    
    // AmazonCognito credential custom class
    final class AmazonCognitoCredential {
        let token: String
        let identityId: String
        
        init(token: String, identityId: String) {
            self.token = token
            self.identityId = identityId
        }
    }
}
