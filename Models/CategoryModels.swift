//
//  CategoryModels.swift
//  TaskTracker
//
//  Created by Ground 4 on 30/03/26.
//

import Foundation
// MARK: - Category Response
struct CategoryListResponse: Decodable {
    let status: Int
    let message: String
    let result: CategoryListResult?
}

struct CategoryListResult: Decodable {
    let data: [CategoryItem]?
}

struct CategoryItem: Decodable {
    let categoryid: String
    let name: String
    let color: String
    let taskCount: Int
}
struct CreateCategoryResponse: Decodable {
    let status: Int
    let message: String
    let result: EmptyResult?
}
struct EmptyResult: Decodable {}
