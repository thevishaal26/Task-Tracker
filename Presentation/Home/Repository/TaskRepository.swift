//
//  TaskRepository.swift
//  TaskTracker
//
//  Created by Ground 4 on 01/04/26.
//


import Foundation
import CoreData
import UIKit

class TaskRepository {
    
    private var context: NSManagedObjectContext {
        return (UIApplication.shared.delegate as! AppDelegate)
            .persistentContainer
            .viewContext
    }
    static let shared = TaskRepository()
    private init() {}
    
    func createTask(
        categoryId: String,
        title: String,
        notes: String?,
        dueOn: String,
        status: Int,
        remindOn: String?,
        remindFlag: Bool,
        attachments: [(name: String, data: Data, mimeType: String)],
        completion: @escaping (Result<Void, APIError>) -> Void
    ) {
        
        var fields: [String: String] = [
            "categoryid": categoryId,
            "title": title,
            "dueOn": dueOn,
            "status": "\(status)",
            "remindFlag": remindFlag ? "1" : "0"
        ]
        
        if let notes = notes {
            fields["notes"] = notes
        }
        
        if let remindOn = remindOn {
            fields["remindOn"] = remindOn
        }
        
        NetworkManager.shared.multipartRequest(
            url: APIEndpoints.createTask,
            fields: fields,
            files: attachments
        ) { (result: Result<CreateTaskResponse, APIError>) in
            
            switch result {
            case .success(let response):
                if response.status == 0 {
                    
                    self.syncTasks()
                    completion(.success(()))
                } else {
                    
                    completion(.failure(.serverError(response.message)))
                }
                
            case .failure(let error):
                
                completion(.failure(error))
            }
        }
    }
    
    func deleteTask(
        taskId: String,
        completion: @escaping (Result<Void, APIError>) -> Void
    ) {
        NetworkManager.shared.request(
            url: APIEndpoints.deleteTask,
            method: "POST",
            body: ["taskid": taskId]
        ) { (result: Result<CreateTaskResponse, APIError>) in
            switch result {
            case .success(let response):
                if response.status == 0 {
                    self.deleteTaskFromCoreData(taskid: taskId)
                    completion(.success(()))
                } else {
                    completion(.failure(.serverError(response.message)))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    func deleteTaskFromCoreData(taskid: String) {
        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
        request.predicate = NSPredicate(format: "taskid == %@", taskid)
        
        do {
            let result = try context.fetch(request)
            if let entity = result.first {
                context.delete(entity)
                try context.save()
                print("🗑 Task deleted from CoreData")
            }
        } catch {
            print("❌ CoreData delete error:", error)
        }
    }
    func updateTask(
        taskId: String,
        categoryId: String?,
        title: String,
        notes: String?,
        dueOn: String,
        status: Int,
        remindOn: String?,
        remindFlag: Bool,
        attachments: [(name: String, data: Data, mimeType: String)],
        removedAttachments: [String],
        completion: @escaping (Result<Void, APIError>) -> Void
    ) {
        
        print("🟡 -------- UPDATE TASK START --------")
        print("🟡 taskId:", taskId)
        
        var fields: [String: String] = [
            "taskid": taskId,
            "title": title,
            "dueOn": dueOn,
            "status": "\(status)",
            "remindFlag": remindFlag ? "1" : "0"
        ]
        
        // ✅ Convert removedAttachments to JSON string
        if let jsonData = try? JSONSerialization.data(withJSONObject: removedAttachments),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            fields["removedAtttachments"] = jsonString
        } else {
            fields["removedAtttachments"] = "[]"
        }
        
        // ✅ Optional fields
        if let categoryId = categoryId, !categoryId.isEmpty {
            fields["categoryid"] = categoryId
        }
        
        if let notes = notes, !notes.isEmpty {
            fields["notes"] = notes
        }
        
        if let remindOn = remindOn, !remindOn.isEmpty {
            fields["remindOn"] = remindOn
        }
        
        // 🔥 DEBUG: Print fields
        print("🟡 FIELDS:")
        fields.forEach { key, value in
            print("   \(key): \(value)")
        }
        
        // 🔥 DEBUG: Attachments
        print("🟡 ATTACHMENTS COUNT:", attachments.count)
        for file in attachments {
            print("   📎 \(file.name) | size: \(file.data.count) bytes | type: \(file.mimeType)")
        }
        
        print("🟡 API:", APIEndpoints.updateTask)
        
        NetworkManager.shared.multipartRequest(
            url: APIEndpoints.updateTask,
            fields: fields,
            files: attachments
        ) { (result: Result<CreateTaskResponse, APIError>) in
            
            print("🟡 -------- UPDATE TASK RESPONSE --------")
            
            switch result {
            case .success(let response):
                print("🟢 STATUS:", response.status)
                print("🟢 MESSAGE:", response.message)
                
                if response.status == 0 {
                    print("✅ Task updated successfully")
                    
                    TaskRepository.shared.syncTasks()
                    
                    completion(.success(()))
                } else {
                    print("🔴 Server Error:", response.message)
                    completion(.failure(.serverError(response.message)))
                }
                
            case .failure(let error):
                print("🔴 Network/API FAILURE:", error)
                completion(.failure(error))
            }
            
            print("🟡 -------- UPDATE TASK END --------")
        }
    }
    func upsertTasks(_ tasks: [TaskItem]) {
        for task in tasks {
            let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
            request.predicate = NSPredicate(format: "taskid == %@" , task.taskid)
            let result  = try? context.fetch(request)
            let entity = result?.first ?? TaskEntity(context: context)
            entity.taskid = task.taskid
            entity.categoryid = task.categoryid
            entity.title = task.title
            entity.notes = task.notes
            entity.dueOn = task.dueOn
            entity.status = Int16(task.status)
            entity.remindOn  = task.remindOn
            entity.remindFlag = task.remindFlag
            
            // attachments
            if let attachments = task.attachments {
                let data = try? JSONEncoder().encode(attachments)
                entity.attachmentsData = data
            }
            
        }
        try? context.save()
        print(" core data tasks updated")
    }
    func syncTasks(completion: ((Bool) -> Void)? = nil) {
        
        HomeRepository.shared.fetchAllTasks { result in
            print("i am sync function ")
            switch result {
                
            case .success(let tasks):
                print("🔄 Sync: fetched \(tasks.count) tasks")
                
                self.upsertTasks(tasks)
                
                completion?(true)
                
            case .failure(let error):
                print("❌ Sync failed:", error)
                completion?(false)
            }
        }
    }
 
}
