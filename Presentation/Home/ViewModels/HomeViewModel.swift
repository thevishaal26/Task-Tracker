//
//  HomeViewModel.swift
//  TaskTracker
//
//  Created by Ground 4 on 04/03/26.
//
import Foundation

class HomeViewModel {
    
    private let repository: HomeRepositoryProtocol
    private(set) var selectedDate: Date = Date()
    private var latestTasks: [TaskItem] = []
    
    
    // MARK: - Reminder Tasks (separate from Home)
    private(set) var reminderTasks: [TaskItem] = []
    var onReminderTasksUpdated: (([TaskItem]) -> Void)?
    // MARK: - Global task store (source of truth)
    var allTasks: [TaskItem] = [] {
        didSet {
            print("📦 HomeViewModel: allTasks updated = \(allTasks.count)")
            print("📦 Reminder eligible tasks = \(allTasks.filter { $0.remindFlag }.count)")
            
            onTasksUpdated?(allTasks)
        }
    }

    // NEW CALLBACK
    var onTasksUpdated: (([TaskItem]) -> Void)?
    // Filters
    var selectedStatus: Int?
    var selectedCategoryId: String?
    
    // API Tasks
    private(set) var overdueTasks: [TaskItem] = []
    private(set) var todayTasks: [TaskItem] = []
    private(set) var tomorrowTasks: [TaskItem] = []
    
    // Callbacks
    var onOverdueTasksUpdated: (() -> Void)?
    var onTodayTasksUpdated: (() -> Void)?
    var onTomorrowTasksUpdated: (() -> Void)?
    var onError: ((String) -> Void)?
    private(set) var categoryMap: [String: CategoryItem] = [:]
    var onCategoriesLoaded: (() -> Void)?
    

        func loadCategories() {
        CategoryRepository().fetchCategoriesFromAPI { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let categories):
                self.categoryMap = Dictionary(uniqueKeysWithValues: categories.map { ($0.categoryid, $0) })
                self.onCategoriesLoaded?()
            case .failure:
                print("❌ Failed to load categories")
            }
        }
    }
    
    init(repository: HomeRepositoryProtocol = HomeRepository()) {
        self.repository = repository
    }
    
    func selectDate(_ date: Date) {
        selectedDate = date
    }
    
    func loadAllTasks() {
        if categoryMap.isEmpty {
            loadCategories()
        }
        loadOverdueTasks()
        loadTodayTasks()
        loadTomorrowTasks()
    }
    
    func updateStatusFilter(_ status: Int?) {
        selectedStatus = status
        loadAllTasks()
    }
    
    func updateCategoryFilter(_ categoryId: String?) {
        selectedCategoryId = categoryId
        loadAllTasks()
    }
    
    private func dateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: selectedDate)
    }
    
  
    func loadAllTasksForReminder() {
        repository.fetchAllTasks { [weak self] result in
            guard let self = self else { return }

            switch result {
            case .success(let tasks):
                print("✅ Reminder API success: \(tasks.count)")
                // 🔥 NEW: Save to CoreData (silent sync)
                TaskRepository.shared.upsertTasks(tasks)

                // ONLY reminder tasks
                self.reminderTasks = tasks.filter { $0.remindFlag }

                print("🔔 Reminder filtered: \(self.reminderTasks.count)")

                self.onReminderTasksUpdated?(self.reminderTasks)
                self.syncNotifications(with: reminderTasks)

            case .failure(let error):
                self.onError?("Failed to load reminder tasks")
                print("❌ \(error)")
            }
        }
    }
    // MARK: - Notification Sync
    private func syncNotifications(with tasks: [TaskItem]) {
        
        print("🔄 Starting notification sync...")
        
        NotificationManager.shared.fetchPendingNotifications { pending in
            
            let result = NotificationManager.shared.computeSyncActions(
                tasks: tasks,
                pending: pending
            )
            
            NotificationManager.shared.performSync(
                toSchedule: result.toSchedule,
                toUpdate: result.toUpdate,
                toRemove: result.toRemove
            )
        }
    }

    func loadOverdueTasks() {
        
        // ✅ 1. LOAD LOCAL FIRST
        overdueTasks = (repository as! HomeRepository)
            .fetchFilteredTasks(
                type: .overdue,
                selectedDate: selectedDate,
                status: selectedStatus,
                categoryid: selectedCategoryId
            )
        
        onOverdueTasksUpdated?()
        mergeTasks()
        
        // ✅ 2. API SYNC
        repository.fetchOverdueTasks(
            date: dateString(),
            status: selectedStatus,
            categoryId: selectedCategoryId
        ) { [weak self] result in
            
            guard let self = self else { return }
            
            switch result {
            case .success(let tasks):
                print("✅ Overdue API success: \(tasks.count)")
                
                TaskRepository.shared.upsertTasks(tasks)
                
                // 🔁 RELOAD FROM DB
                self.overdueTasks = (self.repository as! HomeRepository)
                    .fetchFilteredTasks(
                        type: .overdue,
                        selectedDate: self.selectedDate,
                        status: self.selectedStatus,
                        categoryid: self.selectedCategoryId
                    )
                
                self.onOverdueTasksUpdated?()
                self.mergeTasks()
                
            case .failure(let error):
                print("❌ Overdue API failed: \(error)")
            }
        }
    }
    
    // MARK: - Today
    
    func loadTodayTasks() {
        
        // ✅ LOCAL FIRST
        todayTasks = (repository as! HomeRepository)
            .fetchFilteredTasks(
                type: .today,
                selectedDate: selectedDate,
                status: selectedStatus,
                categoryid: selectedCategoryId
            )
        
        onTodayTasksUpdated?()
        mergeTasks()
        
        // ✅ API
        repository.fetchTodayTasks(
            date: dateString(),
            status: selectedStatus,
            categoryId: selectedCategoryId
        ) { [weak self] result in
            
            guard let self = self else { return }
            
            switch result {
            case .success(let tasks):
                print("✅ Today API success: \(tasks.count)")
                
                TaskRepository.shared.upsertTasks(tasks)
                
                self.todayTasks = (self.repository as! HomeRepository)
                    .fetchFilteredTasks(
                        type: .today,
                        selectedDate: self.selectedDate,
                        status: self.selectedStatus,
                        categoryid: self.selectedCategoryId
                    )
                
                self.onTodayTasksUpdated?()
                self.mergeTasks()
                
            case .failure(let error):
                print("❌ Today API failed: \(error)")
            }
        }
    }
    
    // MARK: - Tomorrow
    
    func loadTomorrowTasks() {
        
        // ✅ LOCAL FIRST
        tomorrowTasks = (repository as! HomeRepository)
            .fetchFilteredTasks(
                type: .tomorrow,
                selectedDate: selectedDate,
                status: selectedStatus,
                categoryid: selectedCategoryId
            )
        
        onTomorrowTasksUpdated?()
        mergeTasks()
        
        // ✅ API
        repository.fetchTomorrowTasks(
            date: dateString(),
            status: selectedStatus,
            categoryId: selectedCategoryId
        ) { [weak self] result in
            
            guard let self = self else { return }
            
            switch result {
            case .success(let tasks):
                print("✅ Tomorrow API success: \(tasks.count)")
                
                TaskRepository.shared.upsertTasks(tasks)
                
                self.tomorrowTasks = (self.repository as! HomeRepository)
                    .fetchFilteredTasks(
                        type: .tomorrow,
                        selectedDate: self.selectedDate,
                        status: self.selectedStatus,
                        categoryid: self.selectedCategoryId
                    )
                
                self.onTomorrowTasksUpdated?()
                self.mergeTasks()
                
            case .failure(let error):
                print("❌ Tomorrow API failed: \(error)")
            }
        }
    }
    private func mergeTasks() {

        self.allTasks = overdueTasks + todayTasks + tomorrowTasks

        latestTasks = allTasks   // 👈 STORE LATEST STATE

        print("🔄 Merged tasks total: \(allTasks.count)")

        onTasksUpdated?(allTasks)
    }
    
    // Add helper
    func categoryName(for categoryId: String) -> String {
        return categoryMap[categoryId]?.name ?? categoryId
    }

    func categoryColor(for categoryId: String) -> String {
        return categoryMap[categoryId]?.color ?? "#888888"
    }

}
