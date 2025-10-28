//
//  LookingRightItemQuestionViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 12/08/25.
//

import SwiftUI

class LookingRightItemQuestionViewModel: ObservableObject {
    @Published var questionText: String = "How long do you usually spend looking for the right item?"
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
}
