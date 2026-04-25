//
//  String+Validation.swift
//  TaskTracker
//
//  Created by Ground 4 on 19/02/26.
//

import Foundation
extension String {
    func isValidEmail() -> Bool {
        let trimmed = self.trimmingCharacters(in: .whitespacesAndNewlines)
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-za-z0-9.-]+\\.[A-za-z]{2,}"
        let emailTest = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailTest.evaluate(with: trimmed)
    }
}

