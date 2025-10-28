//
//  InspoViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 27/08/25.
//

import UIKit

class InspoViewModel: ObservableObject {

    @Published var user: LoginResponse? = nil
    @Published var questionText: String = "What should I wear today?"
    @Published var aiStylistFilterOptionsResponse: [AIStylistFilterOptionsResponse] = []
    @Published var questionId: Int = 0
    @Published var questionType: String = ""
    @Published var aiStylistResponse: AIStylistResponse?
    @Published var isLoading: Bool = true
    @Published var isFilterLoading: Bool = true
    @Published var wearToday: AIStylistFilterResponse?
    
    func fetchData(){
        if let userData = Utility.getUserData(){
            self.user = userData
        }
    }
    
    func loadQuestion(for type: ClothingSurveyQuestion) {
        guard let questions = CacheObject.aiStylistFilterResponse else { return }
        
        if let aiStylistFilterOptions = questions.first(where: { ClothingSurveyQuestion(rawValue: $0.questionType ?? "") == type }) {
            self.wearToday = aiStylistFilterOptions
            questionText = aiStylistFilterOptions.title ?? ""
            questionType = aiStylistFilterOptions.questionType ?? ""
            aiStylistFilterOptionsResponse = aiStylistFilterOptions.aiStylistFilterOptions ?? []
        }
    }
    
    func userData(completion: @escaping () -> Void,failure: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            AuthService.shared.userData { statusCode, response in
                if let res = response{
                    if let userData = Utility.getUserData(){
                        res.authentication = userData.authentication
                        Utility.saveUserData(data: res.toJSON())
                        self.fetchData()
                    }
                }
                completion()
            } failure: { error in
                failure()
                Utility.showAlert(message: error, style: .warning)
            }
        }else{
            Utility.showNoInternetConnectionAlertDialog()
        }
    }
    
    func deleteAccountReason(completion: @escaping () -> Void,failure: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            AuthService.shared.deleteAccountReason { statusCode, response in
                if let res = response{
                    CacheObject.deleteAccountReasonResponse = res
                }
                completion()
            } failure: { error in
                failure()
                Utility.showAlert(message: error, style: .warning)
            }
        }else{
            Utility.showNoInternetConnectionAlertDialog()
        }
    }
    
    func aiStylist(parameters:[String : Any] = [:],completion: @escaping () -> Void,failure: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            self.isLoading = true
            InspoService.shared.aiStylist(url: aiStylistURL, parameters: parameters) { statusCode, response in
                self.isLoading = false
                if let res = response?.aiStylistResponse{
                    self.aiStylistResponse = res
                }
                completion()
            } failure: { error in
                self.isLoading = false
                failure()
                print(error)
                Utility.showAlert(message: error, style: .warning)
            }
        }else{
            Utility.showNoInternetConnectionAlertDialog()
        }
    }
}
