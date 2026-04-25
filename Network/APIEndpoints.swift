//
//  APIEndpoints.swift
//  TaskTracker
//
//  Created by Ground 4 on 29/03/26.
//

import Foundation

enum APIEndpoints {
    
    static let baseURL = "http://192.168.31.173:5000/api"

    // MARK: - Auth
    static let login = "\(baseURL)/auth/login"
    static let signup = "\(baseURL)/auth/signup"
    static let forgotPassword = "\(baseURL)/forgotPassword"
    
    // MARK: - Tasks (add later)
    static let getTasks = "\(baseURL)/getTasks"
    static let getTodayTasks = "\(baseURL)/getTasks"
    static let deleteTask = "\(baseURL)/deleteTask"
    static let createTask = "\(baseURL)/createTask"
    static let updateTask = "\(baseURL)/updateTask"
    // static let tasks = "\(baseURL)/tasks"
    
    // MARK: - Categories (add later)
    static let getCategory = "\(baseURL)/getCategoryTaskCount"
    static let createCategory = "\(baseURL)/createCategory"
    static let deleteCategory = "\(baseURL)/deleteCategory"
    static let updateCategory = "\(baseURL)/updateCategory"
    // MARK: - tasklogs
    static let getTaskLogs = "\(baseURL)/getTasklogs"
    // MARK: - tasklogs
    static let uploadProfileImage = "\(baseURL)/uploadProfileImage"
    static let downloadProfileImage = "\(baseURL)/downloadProfileImage"
    static let removeProfileImage = "\(baseURL)/removeProfileImage"
    static let updateUserDetail = "\(baseURL)/auth/updateUserDetail"

}
