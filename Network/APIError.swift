//
//  APIError.swift
//  TaskTracker
//
//  Created by Ground 4 on 29/03/26.
//
import Foundation

enum APIError: Error {
    case invalidURL
    case noData
    case decodingFailed
    case serverError(String)
    case unauthorized
    case unknown
}
struct APIErrorResponse: Decodable {
    let status: Int
    let message: String
}
