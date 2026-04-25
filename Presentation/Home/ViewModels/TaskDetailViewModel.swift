//
//  TaskDetailViewModel.swift
//  TaskTracker
//
//  Created by Ground 4 on 06/04/26.
//

import Foundation

class TaskDetailViewModel {
    var onAttachmentDownloaded: ((URL) -> Void)?
    var onDownloadError: ((String) -> Void)?
    func downloadAttachment(taskId: String, fileName: String) {
        
        NetworkManager.shared.downloadAttachment(taskId: taskId, fileName: fileName) { [weak self] result in
            
            DispatchQueue.main.async {
                switch result {
                    
                case .success(let data):
                    
                    let tempURL = FileManager.default.temporaryDirectory
                        .appendingPathComponent(fileName)
                    
                    do {
                        print("i am TaskDetailViewModel downloadAttachment function. It is working")
                        try data.write(to: tempURL)
                        self?.onAttachmentDownloaded?(tempURL)
                    } catch {
                        self?.onDownloadError?("Failed to save file")
                    }
                    
                case .failure:
                    self?.onDownloadError?("Download failed")
                }
            }
        }
    }
}
