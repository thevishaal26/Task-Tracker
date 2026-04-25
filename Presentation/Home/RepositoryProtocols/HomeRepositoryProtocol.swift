//
//  HomeRepositoryProtocol.swift
//  TaskTracker
//
//  Created by Ground 4 on 04/03/26.
//

import Foundation

protocol HomeRepositoryProtocol {
    func fetchOverdueTasks(date: String, status: Int?, categoryId: String?, completion: @escaping (Result<[TaskItem], APIError>) -> Void)
    func fetchTodayTasks(date: String, status: Int?, categoryId: String?, completion: @escaping (Result<[TaskItem], APIError>) -> Void)
    func fetchTomorrowTasks(date: String, status: Int?, categoryId: String?, completion: @escaping (Result<[TaskItem], APIError>) -> Void)
    func fetchAllTasks(completion: @escaping (Result<[TaskItem], APIError>) -> Void)
}
