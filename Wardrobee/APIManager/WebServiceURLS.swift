//
//  WebServiceURLS.swift
//  Declic
//
//  Created by Jain Sejal on 18/10/23.
//

import Foundation

////Development
let serverURL        = "https://stage-api.rhythmicstudio.org"
let SOCKET_URL       = serverURL

////Production
//let serverURL        = "https://api.rhythmicstudio.org"
//let SOCKET_URL       = serverURL

let terms_conditions = serverURL + "/terms-and-conditions"
let privacy_policy   = serverURL + "/privacy-policy"
let about_us         = ""
let support          = ""
let appStoreURL = "https://apps.apple.com/us/app/wardrobee/id6751028903"


//MARK: - OnBoarding
let questionnairesURL = serverURL + "/api/v1/onboarding/questionnaires"
let deleteAccountReasonURL = serverURL + "/api/v1/delete-account-reasons"

//MARK: - Auth
let socialLoginURL = serverURL + "/api/v1/auth/social-login"
let logoutURL = serverURL + "/api/v1/auth/logout"

//MARK: - User
let userURL = serverURL + "/api/v1/user"
let updateUserURL = serverURL + "/api/v1/user"
let deleteUserURL = serverURL + "/api/v1/user"

//MARK: - Check App Version
let checkAppVersionURL = serverURL + "/api/v1/check-app-version"

//MARK: - AWS
let awsTokenURL = serverURL + "/api/v1/aws/temp-token"
let tempStoreURL = serverURL + "/api/v1/aws/temporary-s3-media"

//MARK: - AIStylist
let aiStylistURL = serverURL + "/api/v1/ai-stylist/data"
let aiStylistFilterURL  = serverURL + "/api/v1/ai-stylist/filter"
let aiStylistFilterDataURL = serverURL + "/api/v1/ai-stylist/filter-data"
