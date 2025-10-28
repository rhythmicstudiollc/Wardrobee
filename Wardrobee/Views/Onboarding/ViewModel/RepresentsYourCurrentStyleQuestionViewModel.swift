//
//  RepresentsYourCurrentStyleQuestionViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 12/08/25.
//

import SwiftUI

class RepresentsYourCurrentStyleQuestionViewModel: ObservableObject {
    @Published var questionText: String = "Which of these best represents your current style?"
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
