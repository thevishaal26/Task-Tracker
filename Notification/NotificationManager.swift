//
//  NotificationManager.swift
//  TaskTracker
//
//  Created by Ground 4 on 11/04/26.
//
import UserNotifications

final class NotificationManager {
    
    static let shared = NotificationManager()
    private init() {}
    
    private let center = UNUserNotificationCenter.current()
    
    // MARK: - Permission
    
    func requestPermission() {
        print("🔔 Requesting notification permission")
        
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            
            if let error = error {
                print("❌ Permission error: \(error.localizedDescription)")
                return
            }
            
            print("✅ Permission granted: \(granted)")
            
            if !granted {
                print("⚠️ User denied notification permission")
            }
        }
    }
    
    func checkPermissionStatus() {
        center.getNotificationSettings { settings in
            print("🔍 Notification status: \(settings.authorizationStatus.rawValue)")
        }
    }
    
    // MARK: - Schedule
    
    func scheduleReminder(for task: TaskItem) {
        
        print("📌 Attempting to schedule reminder for taskId: \(task.taskid)")
        
        // Validate
        guard task.remindFlag else {
            print("⚠️ Skipping: remindFlag is false")
            return
        }
        
        guard let remindOnString = task.remindOn,
              let remindOn = getDate(from: remindOnString) else {
            print("⚠️ Invalid remindOn for taskId: \(task.taskid)")
            return
        }
        
        guard remindOn > Date() else {
            print("⚠️ Skipping: remindOn is in the past")
            return
        }
        
        // Content
        let content = UNMutableNotificationContent()
        content.title = "Task Reminder"
        content.body = task.title
        content.sound = .default
        
        // Date Components
        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute, .second],
            from: remindOn
        )
        
        // Trigger
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: false
        )
        
        // Request
        let request = UNNotificationRequest(
            identifier: task.taskid,
            content: content,
            trigger: trigger
        )
        
        // Prevent duplicates
        center.removePendingNotificationRequests(withIdentifiers: [task.taskid])
        print("🧹 Cleared existing notification for taskId: \(task.taskid)")
        
        // Schedule
        center.add(request) { error in
            if let error = error {
                print("❌ Failed to schedule: \(error.localizedDescription)")
            } else {
                print("✅ Scheduled reminder for taskId: \(task.taskid) at \(remindOn)")
            }
        }
    }
    
    // MARK: - Cancel
    
    func cancelReminder(taskId: String) {
        print("🗑 Cancelling reminder for taskId: \(taskId)")
        center.removePendingNotificationRequests(withIdentifiers: [taskId])
    }
    
    // MARK: - Update
    
    func updateReminder(for task: TaskItem) {
        
        print("🔄 Updating reminder for taskId: \(task.taskid)")
        
        // Always cancel first
        cancelReminder(taskId: task.taskid)
        
        // Validate again before scheduling
        guard task.remindFlag else {
            print("⚠️ Reminder disabled → not rescheduling")
            return
        }
        
        guard let remindOnString = task.remindOn,
              let remindOn = getDate(from: remindOnString) else {
            print("⚠️ Invalid remindOn for update: \(task.taskid)")
            return
        }
        
        guard remindOn > Date() else {
            print("⚠️ Past date → not rescheduling")
            return
        }
        
        // Schedule again
        scheduleReminder(for: task)
    }
    
    // MARK: - ISO8601 Date Parser
    
    func getDate(from isoString: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: isoString)
    }
    
    // MARK: - Fetch Pending Notifications
    
    func fetchPendingNotifications(completion: @escaping ([String: Date]) -> Void) {
        
        center.getPendingNotificationRequests { requests in
            
            print("📋 Fetching pending notifications...")
            print("📋 Total pending: \(requests.count)")
            
            var result: [String: Date] = [:]
            
            for request in requests {
                
                let id = request.identifier
                
                if let trigger = request.trigger as? UNCalendarNotificationTrigger,
                   let nextDate = trigger.nextTriggerDate() {
                    
                    result[id] = nextDate
                    print("➡️ ID: \(id), Time: \(nextDate)")
                    
                } else {
                    print("⚠️ Skipping non-calendar notification: \(id)")
                }
            }
            
            completion(result)
        }
    }
    
    // MARK: - Compute Sync
    
    func computeSyncActions(
        tasks: [TaskItem],
        pending: [String: Date]
    ) -> (
        toSchedule: [TaskItem],
        toUpdate: [TaskItem],
        toRemove: [String]
    ) {
        
        print("🧠 Computing sync actions...")
        
        var toSchedule: [TaskItem] = []
        var toUpdate: [TaskItem] = []
        var toRemove: [String] = []
        
        var taskMap: [String: TaskItem] = [:]
        
        for task in tasks {
            taskMap[task.taskid] = task
        }
        
        for task in tasks {
            
            guard let remindOnString = task.remindOn,
                  let remindOnDate = getDate(from: remindOnString) else {
                print("⚠️ Invalid remindOn for taskId: \(task.taskid)")
                continue
            }
            
            if let existingDate = pending[task.taskid] {
                
                let diff = abs(remindOnDate.timeIntervalSince(existingDate))
                
                if diff > 60 {
                    print("🔄 Needs update: \(task.taskid)")
                    toUpdate.append(task)
                } else {
                    print("✅ Already in sync: \(task.taskid)")
                }
                
            } else {
                print("➕ Needs scheduling: \(task.taskid)")
                toSchedule.append(task)
            }
        }
        
        for (notificationId, _) in pending {
            if taskMap[notificationId] == nil {
                print("🗑 Stale notification: \(notificationId)")
                toRemove.append(notificationId)
            }
        }
        
        print("📊 Sync Summary:")
        print("➕ Schedule: \(toSchedule.count)")
        print("🔄 Update: \(toUpdate.count)")
        print("🗑 Remove: \(toRemove.count)")
        
        return (toSchedule, toUpdate, toRemove)
    }
    
    // MARK: - Perform Sync
    
    func performSync(
        toSchedule: [TaskItem],
        toUpdate: [TaskItem],
        toRemove: [String]
    ) {
        
        print("🚀 Performing notification sync...")
        
        // 1. Remove stale
        for taskId in toRemove {
            cancelReminder(taskId: taskId)
        }
        
        // 2. Update
        for task in toUpdate {
            updateReminder(for: task)
        }
        
        // 3. Schedule new
        for task in toSchedule {
            scheduleReminder(for: task)
        }
        
        print("✅ Sync execution completed")
        
        // Debug final state
        printPendingNotifications()
    }
    
    // MARK: - Debug
    
    func printPendingNotifications() {
        center.getPendingNotificationRequests { requests in
            
            print("\n📋 --- Pending Notifications ---")
            
            for request in requests {
                if let trigger = request.trigger as? UNCalendarNotificationTrigger,
                   let date = trigger.nextTriggerDate() {
                    print("➡️ ID: \(request.identifier), Time: \(date)")
                    print("🕒 local: \(DateFormatter.localizedString(from: date, dateStyle: .medium, timeStyle: .short))")
                } else {
                    print("➡️ ID: \(request.identifier), Unknown trigger")
                }
            }
            
            print("📋 -----------------------------\n")
        }
    }
  
}
