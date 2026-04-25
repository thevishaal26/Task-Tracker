//
//  ForgotPasswordViewModel.swift
//  TaskTracker
//
//  Created by Ground 4 on 01/04/26.
//

//
//  ForgotPasswordViewModel.swift
//  TaskTracker
//

import Foundation

class ForgotPasswordViewModel {
    
    private let repository = AuthRepository()
    
    var onSuccess: ((String) -> Void)?
    var onFailure: ((String) -> Void)?
    var onLoadingChanged: ((Bool) -> Void)?
    
    func forgotPassword(email: String) {
        guard !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            onFailure?("Please enter your email")
            return
        }
        guard email.isValidEmail() else {
            onFailure?("Please enter a valid email")
            return
        }
        
        onLoadingChanged?(true)
        
        repository.forgotPassword(email: email) { [weak self] result in
            guard let self = self else { return }
            self.onLoadingChanged?(false)
            switch result {
            case .success(let message):
                self.onSuccess?(message)
            case .failure(let error):
                switch error {
                case .serverError(let msg):
                    self.onFailure?(msg)
                default:
                    self.onFailure?("Something went wrong. Try again.")
                }
            }
        }
    }
}
