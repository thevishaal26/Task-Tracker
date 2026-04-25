//
//  CategoryRepository.swift
//  TaskTracker
//
//  Created by Ground 4 on 13/03/26.
//

import Foundation
import CoreData
import UIKit
class CategoryRepository {
    
    private var context: NSManagedObjectContext {
        return (UIApplication.shared.delegate as! AppDelegate)
            .persistentContainer
            .viewContext
    }
    func fetchCategories() ->[CategoryItem] {
        let request: NSFetchRequest<CategoryEntity> = CategoryEntity.fetchRequest()
        do {
            let entities = try context.fetch(request)
            print("entities arrays created and return/ sent to viewModel")
            return entities.map {
                CategoryItem(
                    categoryid: $0.categoryid,
                    name: $0.name,
                    color: $0.color,
                    taskCount: Int($0.taskCount)
                )
            }
            
        }
        catch {
            print("Failed to fetch categories: \(error)")
            return []
        }
    }
    // MARK: - Fetch Categories from API
    func fetchCategoriesFromAPI(completion: @escaping (Result<[CategoryItem], APIError>) -> Void) {
        NetworkManager.shared.request(
            url: APIEndpoints.getCategory,
            method: "GET"
        ) { (result: Result<CategoryListResponse, APIError>) in
            switch result {
            case .success(let response):
                completion(.success(response.result?.data ?? []))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
//    func saveCategory(name: String, colorHex: String) {
//        let entity = CategoryEntity(context: context)
//        entity.categoryId = Int64(Date().timeIntervalSince1970)
//        entity.userId = 1
//        entity.name = name
//        entity.color = colorHex
//        entity.createdAt = Date()
//        entity.updatedAt = Date()
//        saveContext()
//    }
//    func deleteCategory(categoryId: Int) {
//        let request: NSFetchRequest<CategoryEntity> = CategoryEntity.fetchRequest()
//        request.predicate = NSPredicate(format: "categoryId == %d", categoryId)
//        
//        do {
//            let result  = try context.fetch(request)
//            if let entity = result.first {
//                context.delete(entity)
//                saveContext()
//                print("The category has ben deleted successfully from the core data database")
//            }
//        }
//        catch {
//            print("delete error", error)
//        }
//    }
    
    func deleteCategory(
        categoryId: String,
        completion: @escaping (Result<String, APIError>) -> Void
    ) {
        
        let body: [String: Any] = [
            "categoryid": categoryId   // ⚠️ must match backend EXACTLY
        ]
        
        NetworkManager.shared.request(
            url: APIEndpoints.deleteCategory,
            method: "POST",
            body: body,
            requiresAuth: true
        ) { (result: Result<CreateCategoryResponse, APIError>) in
            
            switch result {
                
            case .success(let response):
                
                if response.status == 0 {
                    completion(.success(response.message))
                } else {
                    completion(.failure(.serverError(response.message)))
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    func updateCategory(categoryId: Int, name: String, colorHex: String) {
        let request: NSFetchRequest<CategoryEntity> = CategoryEntity.fetchRequest()
        request.predicate = NSPredicate(format: "categoryId == %d", categoryId)
        
        do {
            let result  = try context.fetch(request)
            if let entity = result.first {
                entity.name = name
                entity.color = colorHex
                saveContext()
                print("The category has ben updated successfully in the core data database")
            }
        }
        catch {
            print("update error", error)
        }
    }
    func updateCategoryAPI(
        categoryId: String,
        name: String,
        colorHex: String,
        completion: @escaping (Result<String, APIError>) -> Void
    ) {
        let body: [String: Any] = [
            "categoryid": categoryId,
            "name": name,
            "color": colorHex
        ]
        NetworkManager.shared.request(
            url: APIEndpoints.updateCategory,
            method: "POST",
            body: body
        ) { (result: Result<CreateCategoryResponse, APIError>) in
            switch result {
            case .success(let response):
                if response.status == 0 {
                    completion(.success(response.message))
                } else {
                    completion(.failure(.serverError(response.message)))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    private func saveContext() {

        do {
            try context.save()
        } catch {
            print("Core Data Save Error:", error)
        }
    }
    func createCategoryAPI(
        name: String,
        colorHex: String,
        completion: @escaping (Result<String, APIError>) -> Void
    ) {

        let body: [String: Any] = [
            "name": name,
            "color": colorHex
        ]

        NetworkManager.shared.request(
            url: APIEndpoints.createCategory,
            method: "POST",
            body: body
        ) { (result: Result<CreateCategoryResponse, APIError>) in

            switch result {

            case .success(let response):
                completion(.success(response.message)) // ✅ IMPORTANT

            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    // MARK: - UPSERT from API → CoreData
    func upsertCategories(_ categories: [CategoryItem]) {

        for category in categories {

            let request: NSFetchRequest<CategoryEntity> = CategoryEntity.fetchRequest()
            request.predicate = NSPredicate(format: "categoryid == %@", category.categoryid)

            do {
                let result = try context.fetch(request)

                if let existing = result.first {
                    // ✅ UPDATE
                    existing.name = category.name
                    existing.color = category.color
                    existing.taskCount = Int64(category.taskCount)
                } else {
                    // ✅ INSERT
                    let entity = CategoryEntity(context: context)
                    entity.name = category.name
                    entity.categoryid = category.categoryid
                    entity.name = category.name
                    entity.color = category.color
                    entity.taskCount = Int64(category.taskCount)
                }

            } catch {
                print("❌ UPSERT ERROR:", error)
            }
        }

        saveContext()
    }
     func deleteCategoryFromLocal(categoryId: String) {

        let request: NSFetchRequest<CategoryEntity> = CategoryEntity.fetchRequest()
        request.predicate = NSPredicate(format: "categoryid == %@", categoryId)

        do {
            let result = try context.fetch(request)
            result.forEach { context.delete($0) }
            print("category deleted from local successfully")
            try context.save()
        } catch {
            print("❌ Local delete error:", error)
        }
    }
     func updateCategoryLocal(categoryId: String, name: String, colorHex: String) {

        let request: NSFetchRequest<CategoryEntity> = CategoryEntity.fetchRequest()
        request.predicate = NSPredicate(format: "categoryid == %@", categoryId)

        do {
            let result = try context.fetch(request)

            if let entity = result.first {
                entity.name = name
                entity.color = colorHex
                try context.save()
            }

        } catch {
            print("❌ Local update error:", error)
        }
    }
}
