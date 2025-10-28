//
//  AWSConfiguration.swift
//  SleepiaApp
//
//  Created by Nikunj Vaghela on 21/03/23.
//

import Foundation
import AWSCore
import AWSS3

//MARK: AWS CREDENTIAL
var AWS_S3_POOL_ID = "us-east-1:f1110f28-458b-4a9d-824f-794ce5236d97"
let AWS_S3_BUCKET_NAME = "wardrobee"
let AWS_S3_BUCKET_URL = "https://\(AWS_S3_BUCKET_NAME).s3-accelerate.amazonaws.com/"
let AWS_CONFIGURATION_KEY = "us-east-1"

//Folders
let AWS_S3_PROFILE_FOLDER = "profile-picture/"

class AWSConfiguration{
    static let shared = { AWSConfiguration() }()

    func initializeS3() {
        let devAuth = AmazonIdentityProvider(regionType: .USEast1, identityPoolId: AWS_S3_POOL_ID, useEnhancedFlow: true, identityProviderManager:nil)
        let credentialsProvider = AWSCognitoCredentialsProvider(regionType: .USEast1, identityProvider:devAuth)
        let configuration = AWSServiceConfiguration(region: .USEast1, credentialsProvider:credentialsProvider)

        AWSServiceManager.default().defaultServiceConfiguration = configuration

        let awsTransferConfiguration = AWSS3TransferUtilityConfiguration()
        awsTransferConfiguration.isAccelerateModeEnabled = true
//        awsTransferConfiguration.timeoutIntervalForResource = 1*60 //1 minutes

        //Register a transfer utility object
        AWSS3TransferUtility.register(with: configuration!,transferUtilityConfiguration: awsTransferConfiguration,forKey: "transfer-utility-with-advanced-options")

        AWSS3.register(with: configuration!, forKey: AWS_CONFIGURATION_KEY)
    }
}
