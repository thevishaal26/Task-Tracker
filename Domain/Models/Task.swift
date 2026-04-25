//
//  Task.swift
//  TaskTracker
//
//  Created by Ground 4 on 01/03/26.
//


struct Task {
    let id: Int
    let userId: Int
    let categoryId: Int
    let title: String
    let notes: String
    let dueData: Date
    let status: TaskStatus
    let reminderTime: Date?
    let createdAt: Date
    let updatedAt: Date
}
