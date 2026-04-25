//
//  ProfileViewModel.swift
//  TaskTracker
//
//  Created by Ground 4 on 08/04/26.
//

import UIKit

final class ProfileViewModel {
    
    private let repository = ProfileRepository()
    
    // Binding closures
    var onImageUpdated: ((UIImage?) -> Void)?
    var onLogsUpdated: (() -> Void)?
    var onError: ((String) -> Void)?
    private(set) var activities: [Activity] = []
    // MARK: - Pagination
    private var currentPage = 1
    private let pageSize = 20
    private var isLoading = false
    private var hasMoreData = true
    // Upload
    
    var onUpdateSuccess: ((UpdateUserResponse.UserData) -> Void)?

    func updateUser(name: String?, oldPassword: String?, newPassword: String?) {

        let request = UpdateUserRequest(
            name: name,
            oldPassword: oldPassword,
            newPassword: newPassword
        )

        repository.updateUserDetail(request: request) { [weak self] result in

            DispatchQueue.main.async {

                switch result {
                case .success(let response):

                    if response.status == 0,
                       let data = response.result?.data {
                        self?.onUpdateSuccess?(data)
                    } else {
                        self?.onError?(response.message)
                    }

                case .failure(let error):
                    self?.onError?(error.localizedDescription)
                }
            }
        }
    }
    func uploadImage(_ image: UIImage) {
        print("✅ ViewModel upload called")
        repository.upload(image: image) { [weak self] result in
            DispatchQueue.main.async {
                print("✅ ViewModel got response")
                switch result {
                case .success:
                    print("✅ Upload success")
                    self?.onImageUpdated?(image)
                case .failure(let error):
                    print("❌ Upload error:", error.localizedDescription)
                    self?.onError?(error.localizedDescription)
                }
            }
        }
    }
    
    // Download
    func downloadImage() {
        print("⬇️ ViewModel download called")
        repository.download { [weak self] image in
            DispatchQueue.main.async {
                print("⬇️ ViewModel got response")
                self?.onImageUpdated?(image)
            }
        }
    }
    
    // Remove
    func removeImage() {
        print("🗑 ViewModel remove called")
        repository.remove { [weak self] result in
            print("🗑 ViewModel got response")
            DispatchQueue.main.async {
                switch result {
                case .success:
                    print("✅ Remove success")
                    self?.onImageUpdated?(nil) // reset to default
                case .failure(let error):
                    print("❌ Remove error:", error.localizedDescription)
                    self?.onError?(error.localizedDescription)
                }
            }
        }
    }
    func fetchLogs(isInitial: Bool = false) {
           
           // Prevent duplicate calls
           if isLoading || !hasMoreData { return }
           
           isLoading = true
           
           if isInitial {
               currentPage = 1
               hasMoreData = true
               activities.removeAll()
           }
           
           repository.fetchTaskLogs(page: currentPage, limit: pageSize) { [weak self] result in
               DispatchQueue.main.async {
                   guard let self = self else { return }
                   self.isLoading = false
                   
                   switch result {
                   case .success(let logs):
                       
                       let newActivities = logs.map { Activity.from($0) }
                       
                       // Check if more data exists
                       if newActivities.count < self.pageSize {
                           self.hasMoreData = false
                       }
                       
                       self.activities.append(contentsOf: newActivities)
                       self.currentPage += 1
                       
                       self.onLogsUpdated?()
                       
                   case .failure(let error):
                       self.onError?(error.localizedDescription)
                   }
               }
           }
       }
    func getUserData() -> (name: String, email: String) {
        let name = UserDefaults.standard.string(forKey: "user_name") ?? "No Name"
        let email = UserDefaults.standard.string(forKey: "user_email") ?? "No Email"
        return (name, email)
    }
}
