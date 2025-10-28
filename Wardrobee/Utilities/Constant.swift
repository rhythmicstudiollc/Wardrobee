//
//  Constant.swift
//  Orbitt
//
//  Created by Jain Sejal on 03/03/25.
//

import Foundation
import UIKit
import NotificationBannerSwift

let USER_DATA                            = "user_data"
let APPLICATION_NAME                     = "Wardrobee"
let IS_LOGIN                             = "is_login"
var userDefaults                         = UserDefaults()
let APPSTORE_LINK_URL                    = ""
let DEVICE_UNIQUE_IDETIFICATION : String = UIDevice.current.identifierForVendor!.uuidString
var currentFcmToken: String?
let systemVersion = UIDevice.current.systemVersion
let SELECTED_LANG                        = "LANGUAGE"
let IS_FINISH_ONBOARDING = "IS_FINISH_ONBOARDING"
let SELECTED_OPTIONS = "SELECTED_OPTIONS"

let EMAIL                                = "email"
let USER_IDD                             = "userid"
let SOCIAL_PROVIDER                      = "SOCIAL_PROVIDER"

enum Language: String {
    case ENGLISH = "en"
}

var isAppInTestMode: Bool  {
#if DEBUG
    return true
#else
    return false
#endif
}

//MARK: - FONTS
enum FontStyle: Int, CaseIterable {
    case regular
    case medium
    case semibold
    case bold
    case extraBold
    
    var fontName: String {
        switch self {
        case .regular:
            return "Satoshi-Regular"
        case .medium:
            return "Satoshi-Medium"
        case .semibold:
            return "Satoshi-SemiBold"
        case .bold:
            return "Satoshi-Bold"
        case .extraBold:
            return "Satoshi-ExtraBold"
        }
    }
    
    static func fontName(for index: Int) -> String {
        return FontStyle(rawValue: index)?.fontName ?? "Inter18pt-Regular"
    }
}

enum OnBoardingFlow:String{
    case clothesQuestionView = "ClothesQuestionView"
    case lookingRightItemQuestionView = "LookingRightItemQuestionView"
    case spendOnClothesQuestionView = "SpendOnClothesQuestionView"
    case outfitInspirationQuestionView = "OutfitInspirationQuestionView"
    case shoppingOnlineQuestionView = "ShoppingOnlineQuestionView"
    case genderQuestionView = "GenderQuestionView"
    case ageQuestionView = "AgeQuestionView"
    case representsYourCurrentStyleQuestionView = "RepresentsYourCurrentStyleQuestionView"
    case styleDrawnToQuestionView = "StyleDrawnToQuestionView"
    case bodyShapeQuestionView = "BodyShapeQuestionView"
    case visualView = "VisualView"
    case visualTwoView = "VisualTwoView"
    case analyzingView = "AnalyzingView"
    case monetizationView = "MonetizationView"
}

enum Inspo:String{
    case profileView = "ProfileView"
    case editProfileView = "EditProfileView"
    case accountSettingView = "AccountSettingView"
    case subscriptionView = "SubscriptionView"
    case deleteAccountView = "DeleteAccountView"
    case showMyLookView = "ShowMyLookView"
    case trendingStyleView = "TrendingStyleView"
    case showMyLookListView = "ShowMyLookListView"
}

enum ClothingSurveyQuestion: String {
    case shopForCloth = "shop_for_cloth"
    case spendLookingForRightItem = "spend_looking_for_right_item"
    case averageMonthlySpendOnClothes = "average_monthly_spend_on_clothes"
    case findOutfitInspiration = "find_outfit_inspiration"
    case biggestChallengeWhenShoppingOnline = "biggest_challenge_when_shopping_online"
    case yourGender = "your_gender"
    case yourAge = "your_age"
    case yourCurrentStyle = "your_current_style"
    case styleAreYouDrawnTo = "style_are_you_drawn_to"
    case bodyShapeYouHaveMale = "body_shape_you_have_male"
    case bodyShapeYouHaveFemale = "body_shape_you_have_female"
    case bodyShapeYouHaveNonBinary = "body_shape_you_have_non_binary"
    case wearToday = "wear_today"
    case yourVibe = "your_vibe"
    case budget = "budget"
    case clothingCategoryForMale = "clothing_category_for_male"
    case clothingCategoryForFemale = "clothing_category_for_female"
    case colors = "colors"
}

var selectedFileData : [SelectedFileData] = []
let JPG_TYPE = ".jpg"
let PDF_TYPE = ".pdf"

func getFileName() -> String{
    return UUID().uuidString
}

struct CacheObject{
    static var questionnairesResponse: [QuestionnairesResponse]?
    static var deleteAccountReasonResponse: [DeleteAccountReasonResponse]?
    static var selectedOptionsRequest: [SelectedOptionsRequest] = []
    static var aiStylistFilterResponse: [AIStylistFilterResponse]?
}

var banner: NotificationBanner?
var fightToastBanner: FloatingNotificationBanner?


enum ReasonType:String{
    case option = "option"
    case text = "text"
}
