//
//  BodyShapeQuestionViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 12/08/25.
//

import SwiftUI

class BodyShapeQuestionViewModel: ObservableObject {
    @Published var questionText: String = "Which body shape you have?"
    @Published var options: [OptionsResponse] = []
    @Published var questionId: Int = 0
    @Published var questionType: String = ""

    func loadQuestion(for type: ClothingSurveyQuestion) {
        guard let questions = CacheObject.questionnairesResponse else { return }
        
        if let question = questions.first(where: { ClothingSurveyQuestion(rawValue: $0.questionType ?? "") == type }) {
            questionText = question.text ?? ""
            questionId = question.id ?? 0
            questionType = question.questionType ?? ""
            options = question.options ?? []
        }
    }
    
    func filterOptions(for type: ClothingSurveyQuestion) -> ClothingSurveyQuestion {
        guard let option = CacheObject.selectedOptionsRequest.first(where: {
            ClothingSurveyQuestion(rawValue: $0.questionType ?? "") == type
        }) else {
            return .bodyShapeYouHaveMale
        }
        
        return option.optionId == 22 ? .bodyShapeYouHaveFemale : option.optionId == 23 ? .bodyShapeYouHaveMale : .bodyShapeYouHaveNonBinary
    }
}
