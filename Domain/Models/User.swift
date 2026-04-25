//
//  User.swift
//  TaskTracker
//
//  Created by Ground 4 on 01/03/26.
//
struct User {
    let id: Int
    let name: String
    let email: String
    let password: String
    let salt: String
    let avatar: String?
    let createdAt: Date
    let updatedAt: Date
}
