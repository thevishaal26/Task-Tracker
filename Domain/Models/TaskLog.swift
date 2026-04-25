//
//  TaskLog.swift
//  TaskTracker
//
//  Created by Ground 4 on 01/03/26.
//
enum TaskActionType: Int {
    case created = 1
    case updated = 2
    case statusChanged = 3
    case categoryChanged = 4
    case completed = 5
    case deleted = 6
}

struct TaskLog {
    let id: Int
    let taskId: Int
    let userId: Int
    let actionType: TaskActionType
    let createdAt: Date
}
