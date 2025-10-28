//
//  ShowMyLookViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 24/09/25.
//

import UIKit

class ShowMyLookViewModel: ObservableObject {

    @Published var isFilterLoading: Bool = true
    @Published var wearToday: AIStylistFilterResponse?
    @Published var yourVibe: AIStylistFilterResponse?
    @Published var budget: AIStylistFilterResponse?
    @Published var colors: AIStylistFilterResponse?
    @Published var category: AIStylistFilterResponse?
    @Published var shoppingFilterResult: [AIStylistProductResponse]?
    @Published var isLoading: Bool = false
    @Published var isAnimatingBottomLoader: Bool = false
    @Published var resetScrollTrigger: Bool = false
    @Published var scrollToTopTrigger: UUID = UUID()
    var count = 0
    var hasMorePage = false
    var noMoreData = false
    
    func loadQuestion() {
        guard let questions = CacheObject.aiStylistFilterResponse else { return }
        self.wearToday = questions.first(where: { $0.questionType == ClothingSurveyQuestion.wearToday.rawValue })
        self.yourVibe  = questions.first(where: { $0.questionType == ClothingSurveyQuestion.yourVibe.rawValue })
        self.budget    = questions.first(where: { $0.questionType == ClothingSurveyQuestion.budget.rawValue })
        self.colors    = questions.first(where: { $0.questionType == ClothingSurveyQuestion.colors.rawValue })

        let genderId: Int?

        if !Utility.isUserAlreadyLogin() {
            var selectedOptions = Utility.getSelectedOptions() ?? []
            if selectedOptions.isEmpty {
                Utility.saveSelectedOptions(CacheObject.selectedOptionsRequest)
                selectedOptions = CacheObject.selectedOptionsRequest
            }

            genderId = selectedOptions.first(where: {
                ClothingSurveyQuestion(rawValue: $0.questionType ?? "") == .yourGender
            })?.optionId
        } else {
            genderId = Utility.getUserData()?.gender?.id
        }

        let nextQuestion: ClothingSurveyQuestion
        switch genderId {
        case 22:
            nextQuestion = .clothingCategoryForFemale
        case 23:
            nextQuestion = .clothingCategoryForMale
        default:
            nextQuestion = .clothingCategoryForFemale
        }
        self.category = questions.first(where: { $0.questionType == nextQuestion.rawValue })
    }
    
    func aiStylist(url:String,parameters:[String : Any],completion: @escaping () -> Void,failure: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            InspoService.shared.aiStylist(url: url, parameters: parameters) { statusCode, response in
                self.hasMorePage = false
                self.isLoading = false
                if let res = response?.aiStylistResponse{
                    if res.shoppingFilterResult?.isEmpty == false{
                        self.noMoreData = false
                        if self.count == 0{
                            // Trigger scroll to top BEFORE setting new data
                            self.scrollToTopTrigger = UUID()
                            self.shoppingFilterResult = res.shoppingFilterResult
                        }else{
                            if let newItems = res.shoppingFilterResult {
                                if self.shoppingFilterResult == nil {
                                    self.shoppingFilterResult = newItems
                                } else {
                                    self.shoppingFilterResult?.append(contentsOf: newItems)
                                }
                            }
                        }
                    }else{
                        self.noMoreData = true
                    }
                    self.count = res.count ?? 0
                }
                self.isAnimatingBottomLoader = false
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
