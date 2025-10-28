//
//  MonetizationViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 12/08/25.
//

import SwiftUI

class MonetizationViewModel: ObservableObject {
    @Published var questionText: String = "How often do you shop for clothes?"
    @Published var options: [OptionsResponse] = []
    @Published var questionId: Int = 0
    @Published var questionType: String = ""
    @Published var user: LoginResponse?
    @Published var isLoading = false

    func loadQuestion(for type: ClothingSurveyQuestion) {
        guard let questions = CacheObject.questionnairesResponse else { return }
        
        if let question = questions.first(where: { ClothingSurveyQuestion(rawValue: $0.questionType ?? "") == type }) {
            questionText = question.text ?? ""
            questionId = question.id ?? 0
            questionType = question.questionType ?? ""
            options = question.options ?? []
        }
    }
    
    func updateUser(parameters:[String : Any],completion: @escaping () -> Void,failure: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            self.isLoading = true
            AuthService.shared.updateUser(parameters: parameters) { statusCode, response in
                self.isLoading = false
                if let res = response{
                    Utility.updateUserData(data: res)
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
