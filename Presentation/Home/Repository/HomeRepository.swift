//
//  HomeRepository.swift
//  TaskTracker
//
//  Created by Ground 4 on 23/03/26.
//
import UIKit
import CoreData

class HomeRepository: HomeRepositoryProtocol {

    private var context: NSManagedObjectContext {
        return (UIApplication.shared.delegate as! AppDelegate)
            .persistentContainer.viewContext
    }
    static let shared = HomeRepository()

    // MARK: Fetch Tasks
    func fetchTasks() -> [TaskEntity] {

        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()

        do {
            return try context.fetch(request)
        } catch {
            print("Fetch error:", error)
            return []
        }
    }
    //Mark: Fetch overdue tasks
    func fetchOverdueTasks(date: String, status: Int?, categoryId: String?, completion: @escaping (Result<[TaskItem], APIError>) -> Void) {
        var url = "\(APIEndpoints.getTasks)?overdue=true&limit=7&offset=0&inputDueDate=\(date)"
        if let status = status { url += "&status=\(status)" }
        if let categoryId = categoryId { url += "&categoryid=\(categoryId)" }
        
        NetworkManager.shared.request(url: url, method: "GET") { (result: Result<TaskListResponse, APIError>) in
            switch result {
            case .success(let response): completion(.success(response.result?.data ?? []))
            case .failure(let error): completion(.failure(error))
            }
        }
    }

    func fetchTodayTasks(date: String, status: Int?, categoryId: String?, completion: @escaping (Result<[TaskItem], APIError>) -> Void) {
        var url = "\(APIEndpoints.getTasks)?dueToday=true&limit=7&offset=0&inputDueDate=\(date)"
        if let status = status { url += "&status=\(status)" }
        if let categoryId = categoryId { url += "&categoryid=\(categoryId)" }
        
        NetworkManager.shared.request(url: url, method: "GET") { (result: Result<TaskListResponse, APIError>) in
            switch result {
            case .success(let response): completion(.success(response.result?.data ?? []))
            case .failure(let error): completion(.failure(error))
            }
        }
    }
    
    func fetchAllTasks(completion: @escaping (Result<[TaskItem], APIError>) -> Void) {

        var url = "\(APIEndpoints.getTasks)"

        NetworkManager.shared.request(url: url, method: "GET") { (result: Result<TaskListResponse, APIError>) in

            switch result {

            case .success(let response):

                let tasks = response.result?.data ?? []

                print("🌐 API ALL TASKS:", tasks.count)
                completion(.success(tasks))

            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    

    func fetchTomorrowTasks(date: String, status: Int?, categoryId: String?, completion: @escaping (Result<[TaskItem], APIError>) -> Void) {
        var url = "\(APIEndpoints.getTasks)?dueTomorrow=true&limit=7&offset=0&inputDueDate=\(date)"
        if let status = status { url += "&status=\(status)" }
        if let categoryId = categoryId { url += "&categoryid=\(categoryId)" }
        
        NetworkManager.shared.request(url: url, method: "GET") { (result: Result<TaskListResponse, APIError>) in
            switch result {
            case .success(let response): completion(.success(response.result?.data ?? []))
            case .failure(let error): completion(.failure(error))
            }
        }
    }
    
    func fetchAllTasksFromCoreData() -> [TaskItem] {
        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
        
        let entities  = (try? context.fetch(request)) ?? []
        return entities.map { entity in
            let attachments: [Attachment]?
            if let data = entity.attachmentsData {
                attachments = try? JSONDecoder().decode([Attachment].self, from: data)
            }else {
                attachments  = nil
            }
            return TaskItem(taskid: entity.taskid, categoryid: entity.categoryid, title: entity.title, notes: entity.notes, dueOn: entity.dueOn, status: Int(entity.status), remindOn: entity.remindOn, remindFlag: entity.remindFlag, attachments: attachments)
        }
    }
    
    func fetchTaskItems() -> [TaskItem] {
        return fetchTasks().map { mapToTaskItem($0)}
    }
    func mapToTaskItem(_ entity: TaskEntity) -> TaskItem {
        var attachments: [Attachment]? = nil

        if let data = entity.attachmentsData {
            // ✅ Decode as [Attachment] — matches how TaskRepository saves it
            attachments = try? JSONDecoder().decode([Attachment].self, from: data)
            print("📎 Decoded attachments: \(attachments?.count ?? 0)")
        }

        return TaskItem(
            taskid: entity.taskid,
            categoryid: entity.categoryid,
            title: entity.title,
            notes: entity.notes,      // ✅ Fix: was entity.title
            dueOn: entity.dueOn,
            status: Int(entity.status),
            remindOn: entity.remindOn,
            remindFlag: entity.remindFlag,
            attachments: attachments
        )
    }
    func fetchFilteredTasks(type: TaskFilterType, selectedDate: Date, status: Int?, categoryid: String?) -> [TaskItem] {
        let tasks = fetchTaskItems()
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [
            .withInternetDateTime,
            .withFractionalSeconds
        ]
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: selectedDate)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let tomorrowStart = endOfDay
        let tomorrowEnd = calendar.date(byAdding: .day, value: 1, to: tomorrowStart)!
        let now = Date()
            
        return tasks.filter { task in
            guard let dueDate = isoFormatter.date(from: task.dueOn) else {
                print("❌ Date parse failed:", task.dueOn)
                return false
            }
            if let categoryid = categoryid,
               task.categoryid != categoryid {
                return false
            }
            // ✅ Status filter
            if let status = status,
               task.status != status {
                return false
            }
            
            switch type {

            case .today:
                return dueDate >= startOfDay && dueDate < endOfDay

            case .tomorrow:
                return dueDate >= tomorrowStart && dueDate < tomorrowEnd

            case .overdue:
                return dueDate < startOfDay && dueDate < now
            }
            
        }
    }
    // MARK: Save
    private func saveContext() {
        do {
            try context.save()
        } catch {
            print("Save error:", error)
        }
    }
    enum TaskFilterType {
        case today
        case tomorrow
        case overdue
    }
}
