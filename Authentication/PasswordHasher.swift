//
//  PasswordHasher.swift
//  TaskTracker
//
//  Created by Ground 4 on 27/02/26.
//
import CryptoKit
import Foundation
struct PasswordHasher {
    static func generateSalt() -> String {
        let salt = UUID().uuidString
        return salt
    }
    static func hash(password: String, salt: String) -> String {
        let combined = password + salt
        let data = Data(combined.utf8)
        let hashed = SHA256.hash(data: data)
        return hashed.compactMap{String(format: "%02x", $0)}.joined()
    }
}

