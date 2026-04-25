//
//  Todo.swift
//  TaskTracker
//
//  Created by Ground 4 on 05/03/26.
//
import Foundation
struct Todo: Codable {
    let userId: Int
    let id: Int
    let title: String
    let completed: Bool
}
