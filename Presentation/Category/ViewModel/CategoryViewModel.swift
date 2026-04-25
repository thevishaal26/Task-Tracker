//
//  CategoryViewModel.swift
//  TaskTracker
//
//  Created by Ground 4 on 12/03/26.
//

import Foundation

class CategoryViewModel {
    
    private let repository = CategoryRepository()
    
    var editingIndex: Int?
    // MARK: - API Categories
    private(set) var apiCategories: [CategoryItem] = []
    var onAPIcategoriesLoaded: (() -> Void)?
    var onError: ((String) -> Void)?

    func loadAPICategories() {

        // 1️⃣ Load from CoreData FIRST (instant UI)
        let local = repository.fetchCategories()

        self.apiCategories = local

        self.onAPIcategoriesLoaded?()

        // 2️⃣ Then call API (background sync)
        repository.fetchCategoriesFromAPI { [weak self] result in
            guard let self = self else { return }

            switch result {
            case .success(let categories):

                print("🌐 API Categories:", categories.count)

                // 🔥 UPSERT into CoreData
                self.repository.upsertCategories(categories)

                // 🔥 RELOAD FROM CORE DATA AGAIN
                let updated = self.repository.fetchCategories()

                self.apiCategories = updated

                self.onAPIcategoriesLoaded?()

            case .failure(let error):
                print("❌ API FAILED (using local data):", error)
            }
        }
    }
  
    func addCategoryFromAPI(
        name: String,
        colorHex: String,
        completion: @escaping (Bool, String?) -> Void
    ) {

        repository.createCategoryAPI(name: name, colorHex: colorHex) { [weak self] result in
            guard let self = self else { return }

            switch result {

            case .success(let message):

                // 🔥 IMPORTANT: DO NOT insert locally

                // 1️⃣ Fetch from API again
                self.repository.fetchCategoriesFromAPI { result in

                    switch result {
                    case .success(let categories):

                        // 2️⃣ UPSERT into CoreData
                        self.repository.upsertCategories(categories)

                        // 3️⃣ Reload UI from CoreData
                        self.loadAPICategories()

                        completion(true, message)

                    case .failure:
                        completion(false, "Sync failed after creation")
                    }
                }

            case .failure(let error):
                completion(false, error.localizedDescription)
            }
        }
    }
    
    
    func validateCategory(name: String?, colorHex: String? ) -> ValidationResult {
        guard let name = name, !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            return .emptyName
        }
        return .success(name, colorHex ?? "#0A84FF")
    }
    
    // MARK: - Delete
    
    func deleteCategory(categoryId: String) {

        repository.deleteCategory(categoryId: categoryId) { [weak self] result in
            guard let self = self else { return }

            switch result {

            case .success:
                print("category deleted from api")
                // 🔥 DELETE FROM CORE DATA
                self.repository.deleteCategoryFromLocal(categoryId: categoryId)

                self.loadAPICategories()

            case .failure(let error):

                switch error {
                case .serverError(let message):
                    self.onError?(message)
                default:
                    self.onError?("Something went wrong")
                }
            }
        }
    }
    
    // MARK: - Edit
    func updateCategoryAPI(
        categoryId: String,
        name: String,
        colorHex: String,
        completion: @escaping (Bool, String?) -> Void
    ) {
        repository.updateCategoryAPI(
            categoryId: categoryId,
            name: name,
            colorHex: colorHex
        ) { [weak self] result in
            guard let self = self else { return }

            switch result {

            case .success:

                // 🔥 UPDATE LOCAL
                self.repository.updateCategoryLocal(
                    categoryId: categoryId,
                    name: name,
                    colorHex: colorHex
                )

                self.loadAPICategories()
                completion(true, nil)

            case .failure(let error):
                completion(false, error.localizedDescription)
            }
        }
    }
}
enum ValidationResult {
    case success(String, String)
    case emptyName
}

