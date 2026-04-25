//
//  SignupViewModel.swift
//  TaskTracker
//
//  Created by Ground 4 on 01/04/26.
//

import Foundation

class SignupViewModel {
    
    private let repository = AuthRepository()
    
    var onSuccess: (() -> Void)?
    var onError: ((String) -> Void)?
    var isLoading: ((Bool) -> Void)?
    
    func signup(name: String, email: String, password: String) {
        
        isLoading?(true)
        
        repository.signupAndLogin(
            name: name,
            email: email,
            password: password
        ) { [weak self] result in
            
            DispatchQueue.main.async {
                self?.isLoading?(false)
                
                switch result {
                case .success:
                    self?.onSuccess?()
                    
                case .failure(let error):
                    self?.onError?(self?.getErrorMessage(error) ?? "Error")
                }
            }
        }
    }
    
    private func getErrorMessage(_ error: APIError) -> String {
        switch error {
        case .invalidURL: return "Invalid URL"
        case .noData: return "No data received"
        case .decodingFailed: return "Parsing error"
        case .unauthorized: return "Unauthorized"
        case .serverError(let msg): return msg
        case .unknown: return "Something went wrong"
        }
    }
}
