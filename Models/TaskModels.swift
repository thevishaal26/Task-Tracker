//
//  TaskModels.swift
//  TaskTracker
//
//  Created by Ground 4 on 30/03/26.
//

//
//  TaskModels.swift
//  TaskTracker
//

import Foundation

// MARK: - Task Response
struct TaskListResponse: Decodable {
    let status: Int
    let message: String
    let result: TaskListResult?
}

struct TaskListResult: Decodable {
    let data: [TaskItem]?
}

struct TaskItem: Decodable {
    let taskid: String
    let categoryid: String
    let title: String
    let notes: String?
    let dueOn: String
    let status: Int
    let remindOn: String?
    let remindFlag: Bool 
    let attachments: [Attachment]?
}

struct Attachment: Codable {
    let fileName: String?
}

struct CreateTaskResponse: Decodable {
    let status: Int
    let message: String
}
struct TaskLogResponse: Decodable {
    let status: Int
    let message: String
    let result: TaskLogResult?
}

struct TaskLogResult: Decodable {
    let data: [TaskLog]?
}

struct TaskLog: Decodable {
    let logid: String
    let taskid: String
    let taskName: String
    let actionType: String
    let oldValue: String?
    let newValue: String?
}
