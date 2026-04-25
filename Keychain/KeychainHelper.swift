//
//  KeychainHelper.swift
//  TaskTracker
//
//  Created by Ground 4 on 29/03/26.
//

import Foundation
import Security

class KeychainHelper {
    
    // MARK: - Shared Instance
    static let shared = KeychainHelper()
    private init() {}
    
    private let tokenKey = "auth_token"
    
    // MARK: - Save Token
    func saveToken(_ token: String) {
        let data = Data(token.utf8)
        
        let query: [String: Any] = [
            kSecClass as String       : kSecClassGenericPassword,
            kSecAttrAccount as String : tokenKey,
            kSecValueData as String   : data
        ]
        
        // Delete old token first
        SecItemDelete(query as CFDictionary)
        
        // Save new token
        SecItemAdd(query as CFDictionary, nil)
    }
    
    // MARK: - Get Token
    func getToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String       : kSecClassGenericPassword,
            kSecAttrAccount as String : tokenKey,
            kSecReturnData as String  : true,
            kSecMatchLimit as String  : kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        SecItemCopyMatching(query as CFDictionary, &result)
        
        guard let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    // MARK: - Delete Token
    func deleteToken() {
        let query: [String: Any] = [
            kSecClass as String       : kSecClassGenericPassword,
            kSecAttrAccount as String : tokenKey
        ]
        SecItemDelete(query as CFDictionary)
    }
    
    // MARK: - Is Logged In
    var isLoggedIn: Bool {
        return getToken() != nil
    }
}
