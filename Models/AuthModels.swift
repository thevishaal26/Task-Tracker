//
//  AuthModels.swift
//  TaskTracker
//
//  Created by Ground 4 on 29/03/26.
//

import Foundation

// MARK: - Login Request
struct LoginRequest: Encodable {
    let email: String
    let password: String
}

// MARK: - Login Response
// Matches your backend response exactly:
// { status: 0, message: "Request Successful", result: { data: { uid, name, email } } }
struct LoginResponse: Decodable {
    let status: Int
    let message: String
    let result: LoginResult?
}

struct LoginResult: Decodable {
    let data: UserData?
}

struct UserData: Decodable {
    let uid: String
    let name: String
    let email: String
}
struct SignupRequest: Encodable {
    let name: String
    let email: String
    let password: String
}

struct SignupResponse: Decodable {
    let status: Int
    let message: String
    let result: SignupResult
}

struct SignupResult: Decodable {
    let data: SignupUser
}

struct SignupUser: Decodable {
    let name: String
    let email: String
}
struct ForgotPasswordResponse: Decodable {
    let status: Int
    let message: String
}

// MARK: - Update User
struct UpdateUserRequest: Encodable {
    let name: String?
    let oldPassword: String?
    let newPassword: String?
    
    enum CodingKeys: String, CodingKey {
        case name
        case oldPassword
        case newPassword
    }
}

struct UpdateUserResponse: Decodable {
    let status: Int
    let message: String
    let result: UpdateUserResult?
    
    struct UpdateUserResult: Decodable {
        let data: UserData?
    }
    
    struct UserData: Decodable {
        let name: String
        let email: String
    }
}
