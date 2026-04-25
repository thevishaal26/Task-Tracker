//
//  LoginViewModel.swift
//  TaskTracker
//
//  Created by Ground 4 on 29/03/26.
//

//
//  LoginViewModel.swift
//  TaskTracker
//

import Foundation

class LoginViewModel {
    
    // MARK: - Repository
    private let repository = AuthRepository()
    
    // MARK: - Callbacks
    var onLoginSuccess: (() -> Void)?
    var onLoginFailure: ((String) -> Void)?
    var onLoadingChanged: ((Bool) -> Void)?
    
    // MARK: - Login
    func login(email: String, password: String) {
        
        // Show loader
        onLoadingChanged?(true)
        
        repository.login(email: email, password: password) { [weak self] result in
            guard let self = self else { return }
            
            // Hide loader
            self.onLoadingChanged?(false)
            
            switch result {
            case .success(let response):
                print("✅ Status: \(response.status)")
                print("✅ Message: \(response.message)")
                
                if response.status == 0 {
                    
                    if let user = response.result?.data {
                        
                        // Save uid
                        KeychainHelper.shared.saveToken(user.uid)
                        
                        // Save name & email
                        UserDefaults.standard.set(user.name, forKey: "user_name")
                        UserDefaults.standard.set(user.email, forKey: "user_email")
                    }
                    
                    self.onLoginSuccess?()
                    
                } else {
                    self.onLoginFailure?(response.message)
                }
                
            case .failure(let error):
                print("❌ Error: \(error)")
                switch error {
                    

                case .unauthorized:
                    self.onLoginFailure?("Invalid email or password")
                case .decodingFailed:
                    self.onLoginFailure?("Something went wrong. Try again.")
                default:
                    self.onLoginFailure?("Cannot connect to server. Check your connection.")
                }
            }
        }
    }
}
