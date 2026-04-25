//
//  AuthRepository.swift
//  TaskTracker
//
//  Created by Ground 4 on 29/03/26.
//
import Foundation

class AuthRepository {
    
    func login(
        email: String,
        password: String,
        completion: @escaping (Result<LoginResponse, APIError>) -> Void
    ) {
        NetworkManager.shared.request(
            url: APIEndpoints.login,
            method: "POST",
            body: ["email": email, "password": password],
            requiresAuth: false,
            completion: completion
        )
    }
    
    func signup(
        name: String,
        email: String,
        password: String,
        completion: @escaping (Result<SignupResponse, APIError>) -> Void
    ) {
        
        let body: [String: Any] = [
            "name": name,
            "email": email,
            "password": password
        ]
        
        NetworkManager.shared.request(
            url: APIEndpoints.signup,
            method: "POST",
            body: body,
            requiresAuth: false,
            completion: completion
        )
    }
    
    func signupAndLogin(
        name: String,
        email: String,
        password: String,
        completion: @escaping (Result<Void, APIError>) -> Void
    ) {
        
        signup(name: name, email: email, password: password) { result in
            switch result {
            case .success:
                
                // 🔥 Login after signup
                self.login(email: email, password: password) { loginResult in
                    switch loginResult {
                    case .success:
                        
                        // ✅ DO NOTHING (cookie handled automatically)
                        completion(.success(()))
                        
                    case .failure(let error):
                        completion(.failure(error))
                    }
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    func forgotPassword(
        email: String,
        completion: @escaping (Result<String, APIError>) -> Void
    ) {
        NetworkManager.shared.request(
            url: APIEndpoints.forgotPassword,
            method: "POST",
            body: ["email": email]
        ) { (result: Result<ForgotPasswordResponse, APIError>) in
            switch result {
            case .success(let response):
                if response.status == 0 {
                    completion(.success(response.message))
                } else {
                    completion(.failure(.serverError(response.message)))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
