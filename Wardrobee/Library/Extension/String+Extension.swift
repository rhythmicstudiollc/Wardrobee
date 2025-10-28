//
//  String+Extension.swift
//  Orbitt
//
//  Created by Jain Sejal on 06/03/25.
//

import Foundation
import UIKit

extension String {
    func strikeThrough() -> NSAttributedString {
        let attributeString =  NSMutableAttributedString(string: self)
        attributeString.addAttribute(
            NSAttributedString.Key.strikethroughStyle,
            value: NSUnderlineStyle.single.rawValue,
            range:NSMakeRange(0,attributeString.length))
        return attributeString
    }
    
    var trimmed: String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    func fileName() -> String {
        return URL(fileURLWithPath: self).deletingPathExtension().lastPathComponent
    }

    func fileExtension() -> String {
        return URL(fileURLWithPath: self).pathExtension
    }
    
    func validateUsername() -> String? {
        let regex = "^(?!__)(?!^\\d+$)[a-z0-9_](?!.*(\\.\\.|__))[a-z0-9._]{0,28}[a-z0-9_]$"

        let username = self.trimmingCharacters(in: .whitespacesAndNewlines)

        if username.range(of: regex, options: .regularExpression) == nil {
            if username.count < 2 {
                return Utility.getLocalizedString(value: "Username must be at least 2 characters long.")
            }else if username.count > 30 {
                return Utility.getLocalizedString(value: "Username must not exceed 30 characters.")
            } else if username.first == "." {
                return Utility.getLocalizedString(value: "Username cannot start with a dot")
            } else if username.contains("..") || username.contains("__") {
                return Utility.getLocalizedString(value: "Username cannot contain consecutive dots or underscores.")
            } else if username.allSatisfy({ $0.isNumber }) {
                return Utility.getLocalizedString(value: "Username cannot consist only of numbers.")
            } else if username.range(of: "[A-Z]", options: .regularExpression) != nil {
                return Utility.getLocalizedString(value: "Username cannot contain uppercase letters.")
            } else if !(username.last!.isLetter || username.last!.isNumber || username.last == "_") {
                return Utility.getLocalizedString(value: "Username must end with a letter, number, or underscore.")
            }
            return Utility.getLocalizedString(value: "Username contains invalid characters. Only letters, digits, dots, and underscores are allowed.")
        }
        return nil
    }
    
    func removingWhitespaces() -> String {
        return components(separatedBy: .whitespaces).joined()
    }
}
