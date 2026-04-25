//
//  AddTaskViewModel.swift
//  TaskTracker
//
//  Created by Ground 4 on 24/03/26.
//

//
//  AddTaskViewModel.swift
//  TaskTracker
//

import Foundation

class AddTaskViewModel {
    
    // MARK: - Data
    var existingAttachments: [String] = [] // filenames from backend
    var newAttachments: [(name: String, data: Data, mimeType: String)] = []
    var isReminderEnabled: Bool = false
    var reminderTime: Date?
    var notes: String?
    var categoryId: String?      // ← String UUID now
    var status: String? = "Pending"
    var title: String = ""
    var dueDate: Date?
    var dueTime: Date?
    var remindFlag: Bool = false
    
    // MARK: - Callbacks
    var onAttachmentUpdated: (() -> Void)?
    var onReminderChanged: ((Bool) -> Void)?
    var onFormValidityChanged: ((Bool) -> Void)?
    var onTaskCreated: (() -> Void)?
    var onTaskUpdated: (() -> Void)?
    var onTaskError: ((String) -> Void)?
    var onAttachmentDownloaded: ((URL) -> Void)?
    var onDownloadError: ((String) -> Void)?
    var taskId: String?
    var isEditMode: Bool = false
    var removedAttachments: [String] = []
    // MARK: - Attachments
    
    func addAttachment(name: String, data: Data, mimeType: String) {
        newAttachments.append((name: name, data: data, mimeType: mimeType))
        onAttachmentUpdated?()
    }
    
//    func removeAttachment(at index: Int) {
//        attachments.remove(at: index)
//        onAttachmentUpdated?()
//    }
    
    // MARK: - Validation
    func isFormValid() -> Bool {
        
        // ✅ Existing validation (UNCHANGED)
        let isBasicValid = categoryId != nil &&
                           !title.trimmingCharacters(in: .whitespaces).isEmpty
        
        // ✅ New validation for reminder
        if remindFlag {
            return isBasicValid && reminderTime != nil
        }
        
        return isBasicValid
    }
    
    func updateFormState() {
        onFormValidityChanged?(isFormValid())
    }
    
    // MARK: - Reminder
    func setReminderEnabled(_ enabled: Bool) {
        isReminderEnabled = enabled
        remindFlag = enabled
        if !enabled { reminderTime = nil }
        onReminderChanged?(enabled)
    }
    
    // MARK: - Status mapping
    var statusCode: Int {
        switch status {
        case "Pending":   return 1
        case "Ongoing":   return 2
        case "Completed": return 3
        default:          return 1
        }
    }
    
    // MARK: - Date formatting
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        formatter.timeZone = TimeZone.current
        return formatter.string(from: date)
    }
    
    var dueDateString: String? {
        guard let date = dueDate, let time = dueTime else { return nil }

        let calendar = Calendar.current

        let dateComponents = calendar.dateComponents([.year, .month, .day], from: date)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: time)

        var combined = DateComponents()
        combined.year = dateComponents.year
        combined.month = dateComponents.month
        combined.day = dateComponents.day
        combined.hour = timeComponents.hour
        combined.minute = timeComponents.minute

        guard let finalDate = calendar.date(from: combined) else { return nil }

        // ✅ THIS WILL NOW RETURN LOCAL STRING
        return formatDate(finalDate)
    }
    
    var reminderDateString: String? {
        guard let date = reminderTime else { return nil }
        return formatDate(date)
    }
    // MARK: - Create Task
    // MARK: - Create Task
    func createTask() {
        guard isFormValid() else { return }
        guard let categoryId = categoryId else { return }
        guard let dueOn = dueDateString else {
            onTaskError?("Please select both date and time")
            return
        }

        TaskRepository.shared.createTask(
            categoryId: categoryId,
            title: title,
            notes: notes,
            dueOn: dueOn,
            status: statusCode,
            remindOn: reminderDateString, // keep for backend (date only)
            remindFlag: remindFlag,
            attachments: newAttachments
        ) { [weak self] result in
            guard let self = self else { return }

            switch result {
            case .success:
                self.newAttachments.removeAll()
                self.removedAttachments.removeAll()
                // ✅ USE reminderTime directly
                print("🧪 UTC STRING:", dueDateString ?? "")
                print("🧪 remindFlag: \(self.remindFlag)")
                print("🧪 reminderTime: \(String(describing: self.reminderTime))")
                self.onTaskCreated?()

                
            case .failure:
                self.onTaskError?("Failed to create task")
            }
        }
    }

    // MARK: - Update Task
    // MARK: - Update Task
    func updateTask() {
        guard isFormValid() else { return }
        guard let taskId = taskId else { return }
        print("1")
        TaskRepository.shared.updateTask(
            taskId: taskId,
            categoryId: categoryId!,
            title: title,
            notes: notes,
            dueOn: dueDateString!,
            status: statusCode,
            remindOn: reminderDateString,
            remindFlag: remindFlag,
            attachments: newAttachments,
            removedAttachments: removedAttachments
        ) { [weak self] result in
            guard let self = self else { return }
            print("2")
            switch result {
            case .success:
                print("3")
                self.newAttachments.removeAll()
                self.removedAttachments.removeAll()
                self.onTaskUpdated?()
                

            case .failure:
                print("4")
                self.onTaskError?("Failed to update task")
            }
        }
    }
    
    func removeAttachment(at index: Int) {

        if index < existingAttachments.count {
            // removing old file
            let name = existingAttachments[index]
            removedAttachments.append(name)
            existingAttachments.remove(at: index)
        } else {
            // removing new file
            let newIndex = index - existingAttachments.count
            newAttachments.remove(at: newIndex)
        }

        onAttachmentUpdated?()
    }
    
    // MARK: - Create Task
 
}

