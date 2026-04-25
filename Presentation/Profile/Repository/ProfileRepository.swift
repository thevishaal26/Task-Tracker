//
//  ProfileRepository.swift
//  TaskTracker
//
//  Created by Ground 4 on 08/04/26.
//

import UIKit

final class ProfileRepository {
    static let shared = ProfileRepository()
    func upload(image: UIImage, completion: @escaping (Result<Void, Error>) -> Void) {
        print("✅ Repository upload called")
        NetworkManager.shared.uploadImage(
            url: APIEndpoints.uploadProfileImage,
            image: image
        ) { result in
            print("✅ Repository got response")
            switch result {
            case .success:
                completion(.success(()))
            case .failure(let error):
                print("❌ Repository error:", error)
                completion(.failure(error))
            }
        }
    }
    
    func download(completion: @escaping (UIImage?) -> Void) {
        print("⬇️ Repository download called")
        NetworkManager.shared.downloadImage(
            url: APIEndpoints.downloadProfileImage,
            completion: completion
        )
    }
    
    func remove(completion: @escaping (Result<Void, Error>) -> Void) {
        print("🗑 Repository remove called")
        NetworkManager.shared.deleteRequest(
            url: APIEndpoints.removeProfileImage
        ) {
            result in
            print("🗑 Repository got response")
            switch result {
            case .success:
                completion(.success(()))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    func fetchTaskLogs(page: Int, limit: Int, completion: @escaping (Result<[TaskLog], Error>) -> Void) {
        
        guard var components = URLComponents(string: APIEndpoints.getTaskLogs) else {
            return
        }
        
        components.queryItems = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "limit", value: "\(limit)")
        ]
        
        guard let urlString = components.url?.absoluteString else {
            return
        }
        print("📡 URL:", urlString)
        
        NetworkManager.shared.request(
            url: urlString,
            method: "GET"
        ) { (result: Result<TaskLogResponse, APIError>) in
            
            switch result {
            case .success(let response):
                completion(.success(response.result?.data ?? []))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    func updateUserDetail(
        request: UpdateUserRequest,
        completion: @escaping (Result<UpdateUserResponse, APIError>) -> Void
    ) {
        var body: [String: Any] = [:]
        
        if let name = request.name, !name.isEmpty {
            body["name"] = name
        }
        if let oldPassword = request.oldPassword, !oldPassword.isEmpty {
            body["oldPassword"] = oldPassword
        }
        if let newPassword = request.newPassword, !newPassword.isEmpty {
            body["newPassword"] = newPassword
        }
        
        print("🟡 updateUserDetail body: \(body)")
        
        NetworkManager.shared.request(
            url: APIEndpoints.updateUserDetail,
            method: "POST",
            body: body
        ) { (result: Result<UpdateUserResponse, APIError>) in
            switch result {
            case .success(let response):
                print("✅ updateUserDetail response: status=\(response.status) message=\(response.message)")
                completion(.success(response))
            case .failure(let error):
                print("❌ updateUserDetail error: \(error)")
                completion(.failure(error))
            }
        }
    }
}
