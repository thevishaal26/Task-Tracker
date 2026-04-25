//
//  TaskDetailViewController.swift
//  TaskTracker
//
//  Created by Ground 4 on 01/04/26.
//



import Foundation
import UIKit
import QuickLook

class TaskDetailViewController: BaseViewController {
    
    var task: TaskItem?
    var onTaskDeleted: (() -> Void)?
    let viewModel = HomeViewModel()
    let taskDetailViewModel = TaskDetailViewModel()
    private var previewURL: URL?
    private var selectedStatusCode: Int = 0  // 0 = unchanged
    // MARK: - Outlets
    @IBOutlet weak var statusSelectionDropdownButton: UIButton!
    @IBOutlet weak var attachmentsCard: UIView!
    @IBOutlet weak var notesCard: UIView!
    @IBOutlet weak var CardContainer: UIView!
    @IBOutlet weak var reminderCard: UIView!
    @IBOutlet weak var attachmentListLabel: UILabel!
    @IBOutlet weak var timeLabelForReminder: UILabel!
    @IBOutlet weak var textViewForNotes: UITextView!
    @IBOutlet weak var categoryContainerView: UIView!
    @IBOutlet weak var categoryCircleView: UIView!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var statusContainerView: UIView!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var dueTimeLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    
    @IBOutlet weak var markAsCompletedButtonCard: UIView!
    @IBOutlet weak var notesLabelForNotesCard: UILabel!
    @IBOutlet weak var attachmentLabelForAttachmentCard: UILabel!
    
    
    @IBOutlet weak var taskTitleLabel: UILabel!
    var categoryName: String = ""
    var categoryColorHex: String = "#888888"
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBorders()
        setupDropdownButton(statusSelectionDropdownButton, title: "Select Status")
        setupStatusMenu()
        populateData()
        setupBindings()
        setupAttachmentTap()
    }
    private func setupBindings() {
        
        taskDetailViewModel.onAttachmentDownloaded = { [weak self] fileURL in
            self?.openFile(url: fileURL)
        }
        
        taskDetailViewModel.onDownloadError = { [weak self] message in
            self?.showError(message)
        }
    }
    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    private func setupAttachmentTap() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(attachmentCardTapped))
        attachmentsCard.isUserInteractionEnabled = true
        attachmentsCard.addGestureRecognizer(tap)
    }
    @objc private func attachmentCardTapped() {
        handleAttachmentTap()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusContainerView.layer.cornerRadius = 10
        categoryContainerView.layer.cornerRadius = 10
        categoryCircleView.layer.cornerRadius = categoryCircleView.frame.height / 2
        
//        if let task = task {
//            let (_, statusColor) = statusAppearance(for: task.status)
//            statusContainerView.backgroundColor = statusColor.withAlphaComponent(0.12)
//            let categoryColor = UIColor(hex: task.categoryid) ?? .systemBlue
//            categoryContainerView.backgroundColor = categoryColor.withAlphaComponent(0.12)
//        }
    }
    
    // MARK: - Setup
    private func setupBorders() {
        let borderColor = UIColor(hex: "dadadb")?.cgColor
        CardContainer.layer.borderColor = borderColor
        statusSelectionDropdownButton.layer.borderColor = borderColor
        notesCard.layer.borderColor = borderColor
        attachmentsCard.layer.borderColor = borderColor
        reminderCard.layer.borderColor = borderColor
    }
    private func openFile(url: URL) {
        previewURL = url
        
        let previewController = QLPreviewController()
        previewController.dataSource = self
        print(" i am openFile function of TaskDetailViewController")
        present(previewController, animated: true)
    }
    
    // MARK: - Populate
    private func populateData() {
        guard let task = task else {
            print("❌ task is nil in populateData")
            return
        }
        // task title
        taskTitleLabel.text = task.title
        // Status
        let (statusText, statusColor) = statusAppearance(for: task.status)
        if statusText == "Completed" {
            markAsCompletedButtonCard.isHidden = true
            
        }
        statusSelectionDropdownButton.isUserInteractionEnabled = false
        statusLabel.text = statusText
        statusLabel.textColor = statusColor
        statusContainerView.backgroundColor = statusColor.withAlphaComponent(0.12)
        setupDropdownButton(statusSelectionDropdownButton, title: statusText)
        statusSelectionDropdownButton.tintColor = statusColor
        statusSelectionDropdownButton.setTitleColor(statusColor, for: .normal)
        
        
        // Category
        // Category
        let catColor = UIColor(hex: categoryColorHex) ?? .systemBlue
        categoryLabel.text = categoryName
        categoryLabel.textColor = catColor
        categoryCircleView.backgroundColor = catColor
        categoryContainerView.backgroundColor = catColor.withAlphaComponent(0.12)
        
        // Notes
        if let notes = task.notes, !notes.isEmpty {
            textViewForNotes.text = notes
            textViewForNotes.textColor = .label
        } else {
            notesCard.isHidden = true
            notesLabelForNotesCard.isHidden = true
            textViewForNotes.text = "No notes added"
            textViewForNotes.textColor = .tertiaryLabel
        }
        
        // Date & Time
        print("this is what i get from backend ", task.dueOn)
        if let date = parseDate(task.dueOn) {
            dateLabel.text = formatDate(date)
            dueTimeLabel.text = formatDueTime(date)
        } else {
            dateLabel.text = "--"
            dueTimeLabel.text = "--"
        }
        
        // Reminder
        if task.remindFlag, let remindOn = task.remindOn, let reminderDate = parseDate(remindOn) {
            let calendar = Calendar.current
            let timeFormatter = DateFormatter()
            timeFormatter.dateFormat = "h:mm a"
            let timeString = timeFormatter.string(from: reminderDate)
            
            if calendar.isDateInToday(reminderDate) {
                timeLabelForReminder.text = "Today at \(timeString)"
            } else if calendar.isDateInTomorrow(reminderDate) {
                timeLabelForReminder.text = "Tomorrow at \(timeString)"
            } else if calendar.isDateInYesterday(reminderDate) {
                timeLabelForReminder.text = "Yesterday at \(timeString)"
            } else {
                let dayFormatter = DateFormatter()
                dayFormatter.dateFormat = "MMM d"
                timeLabelForReminder.text = "\(dayFormatter.string(from: reminderDate)) at \(timeString)"
            }
            timeLabelForReminder.textColor = .label
        } else {
            reminderCard.isHidden = true
            timeLabelForReminder.text = "No reminder set"
            timeLabelForReminder.textColor = .tertiaryLabel
        }
        
        // Attachments
        if let attachments = task.attachments, !attachments.isEmpty {
            attachmentListLabel.text = "\(attachments.count) attachment\(attachments.count > 1 ? "s" : "")"
            attachmentListLabel.textColor = .label
        } else {
            attachmentsCard.isHidden = true
            attachmentLabelForAttachmentCard.isHidden = true
            attachmentListLabel.text = "No attachments"
            attachmentListLabel.textColor = .tertiaryLabel
        }
    }
    
    // MARK: - IBActions
    @IBAction func backButtonTapped(_ sender: Any) {
        if selectedStatusCode != 0 && selectedStatusCode != task?.status {
            updateStatusOnly()
        } else {
            navigationController?.popViewController(animated: true)
        }
    }

    private func updateStatusOnly() {
        guard let task = task else { return }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        
        let dueOn: String
        if let date = inputFormatter.date(from: task.dueOn) {
            dueOn = formatter.string(from: date)
        } else {
            dueOn = task.dueOn
        }
        
        // Convert remindOn if exists
        var remindOnString: String? = nil
        if let remindOn = task.remindOn,
           let remindDate = inputFormatter.date(from: remindOn) {
            remindOnString = formatter.string(from: remindDate)
        }
        
        TaskRepository.shared.updateTask(
            taskId: task.taskid,
            categoryId: task.categoryid,
            title: task.title,
            notes: task.notes,
            dueOn: dueOn,
            status: selectedStatusCode,
            remindOn: remindOnString,              // ← renamed
            remindFlag: task.remindFlag,      // ← true if task had reminder
            attachments: [],
            removedAttachments: []
        ) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success:
                print("✅ Status updated to: \(self.selectedStatusCode)")
                NotificationCenter.default.post(
                    name: NSNotification.Name("TaskCreated"),
                    object: nil
                )
                TaskRepository.shared.syncTasks()
                self.navigationController?.popViewController(animated: true)
            case .failure:
                print("❌ Status update failed")
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    
    @IBAction func editButtonTapped(_ sender: Any) {
        goToEditTask()
    }
    func goToEditTask() {
        let storyboard = UIStoryboard(name: "AddTask", bundle: nil)
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "AddTaskViewController"
        ) as? AddTaskViewController else { return }
        
        vc.taskToEdit = task
        vc.isEditMode = true
        // ✅ PASS CATEGORY DATA (VERY IMPORTANT)
            vc.selectedCategoryName = categoryName
            vc.selectedCategoryColorHex = categoryColorHex
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }
    
    @IBAction func deleteTaskButtonTapped(_ sender: Any) {
        guard let task = task else { return }
        let alert = UIAlertController(
            title: "Delete Task",
            message: "Are you sure you want to delete \"\(task.title)\"?",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.performDelete(taskId: task.taskid)
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    
    @IBAction func markAsCompletedButtonTapped(_ sender: UIButton) {
        
        let (_, completedColor) = statusAppearance(for: 3)
        
        // ✅ Update dropdown UI
        setupDropdownButton(statusSelectionDropdownButton, title: "Completed")
        
        var config = statusSelectionDropdownButton.configuration
        config?.baseForegroundColor = completedColor
        statusSelectionDropdownButton.configuration = config
        
        // ✅ Update status label UI
        statusLabel.text = "Completed"
        statusLabel.textColor = completedColor
        statusContainerView.backgroundColor = completedColor.withAlphaComponent(0.12)
        
        // ✅ Save status
        selectedStatusCode = 3
        
        // 🔥 NEW: Hide button
        sender.isHidden = true
        
        // 🔥 NEW: Disable dropdown
        statusSelectionDropdownButton.isUserInteractionEnabled = false
        statusSelectionDropdownButton.alpha = 0.5   // visual feedback
        attachmentsCard.isUserInteractionEnabled = false
        attachmentListLabel.isUserInteractionEnabled = false
        attachmentListLabel.alpha = 0.5
        
        print("✅ Task marked as completed + UI locked")
    }
    private func handleAttachmentTap() {
        guard let attachments = task?.attachments, !attachments.isEmpty else {
            showNoAttachmentAlert()
            return
        }
        
        let alert = UIAlertController(
            title: "Attachments",
            message: "Select a file",
            preferredStyle: .actionSheet
        )
        
        for attachment in attachments {
            let action = UIAlertAction(title: attachment.fileName, style: .default) { _ in
                self.openAttachment(attachment)
            }
            alert.addAction(action)
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        if let popover = alert.popoverPresentationController {
            popover.sourceView = attachmentsCard
            popover.sourceRect = attachmentsCard.bounds
        }
        
        present(alert, animated: true)
    }
    private func showNoAttachmentAlert() {
        let alert = UIAlertController(
            title: "No Attachments",
            message: "This task has no attachments.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    private func openAttachment(_ attachment: Attachment) {
        
        guard let taskId = task?.taskid else { return }
        print("i am trying to open the attachment", attachment.fileName ?? "no attachement")
        taskDetailViewModel.downloadAttachment(taskId: taskId, fileName: attachment.fileName ?? " ")
        
        // Next step → open PDF / Image viewer
    }
    
    // MARK: - Delete
    private func performDelete(taskId: String) {
        TaskRepository.shared.deleteTask(taskId: taskId) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success:
                print("✅ Task deleted: \(taskId)")
                // Cancel notification for deleted task
                    NotificationManager.shared.cancelReminder(taskId: taskId)
                self.onTaskDeleted?()
                self.navigationController?.popViewController(animated: true)
            case .failure:
                let alert = UIAlertController(
                    title: "Error",
                    message: "Failed to delete task. Try again.",
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                self.present(alert, animated: true)
            }
        }
    }
    
    // MARK: - Helpers
    private func statusAppearance(for status: Int) -> (String, UIColor) {
        switch status {
        case 1: return ("Pending", .systemRed)
        case 2: return ("Ongoing",  .systemBlue)
        case 3: return ("Completed", .systemGreen)
        default: return ("Unknown",  .secondaryLabel)
        }
    }
    
    private func parseDate(_ dateString: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        guard let parsedDate = formatter.date(from: dateString) else {
            print("Failed to parse date string: \(dateString)")
            return nil
        }

        // 1. Create a display string for debugging/UI
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        displayFormatter.timeZone = TimeZone(identifier: "Asia/Kolkata")
        
        let localString = displayFormatter.string(from: parsedDate)
        
        print("Original UTC from backend: \(dateString)")
        print("Converted Local String (IST): \(localString)")

        // 2. Return the Date object (Note: parsedDate itself is just a point in time)
        return parsedDate
    }


    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "d MMM"
        formatter.timeZone = .current // Keep in UTC to avoid IST shift

        let result = formatter.string(from: date)
        print("Date after formatting: \(result)")
        return result
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "h:mm a"
        formatter.timeZone = .current// Keep in UTC to avoid IST shift

        let result = formatter.string(from: date)
        print("Time after formatting: \(result)")
        return result
    }



    private func formatDueTime(_ date: Date) -> String {

        let calendar = Calendar.current

        let time = formatTime(date)

        if calendar.isDateInToday(date) {
            return "Today at \(time)"
        } else if calendar.isDateInTomorrow(date) {
            return "Tomorrow at \(time)"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday at \(time)"
        } else {
            return "\(formatDate(date)) at \(time)"
        }
    }
}

// MARK: - Dropdown
extension TaskDetailViewController {
    
    func setupDropdownButton(_ button: UIButton, title: String) {
        var config = UIButton.Configuration.filled()

        config.title = title
        config.baseBackgroundColor = .systemBackground
        config.baseForegroundColor = .label
        //config.image = UIImage(systemName: "chevron.down")
        config.imagePlacement = .trailing
        config.imagePadding = 8
        config.titleAlignment = .leading
        config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12)

        button.configuration = config

        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor(hex: "#dadadb")?.cgColor
        button.layer.cornerRadius = 12
    }
    
    private func setupStatusMenu() {
        let statuses: [(title: String, icon: String, status: Int)] = [
            ("Pending",   "clock",            1),
            ("Ongoing",   "pencil",           2),
            ("Completed", "checkmark.circle", 3)
        ]
        
        let actions = statuses.map { item in
            UIAction(
                title: item.title,
                image: UIImage(systemName: item.icon)
            ) { [weak self] _ in
                guard let self = self else { return }
                
                let (_, color) = self.statusAppearance(for: item.status)
                
                // Update dropdown UI
                self.setupDropdownButton(self.statusSelectionDropdownButton, title: item.title)
                
                var config = self.statusSelectionDropdownButton.configuration
                config?.baseForegroundColor = color
                self.statusSelectionDropdownButton.configuration = config
                
                // Update status display
                self.statusLabel.text = item.title
                self.statusLabel.textColor = color
                self.statusContainerView.backgroundColor = color.withAlphaComponent(0.12)
                
                // Save selected status
                self.selectedStatusCode = item.status
                
                print("✅ Status selected: \(item.title)")
            }
        }
        
        statusSelectionDropdownButton.menu = UIMenu(children: actions)
        statusSelectionDropdownButton.showsMenuAsPrimaryAction = true
    }
}
extension TaskDetailViewController: QLPreviewControllerDataSource {
    
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        return previewURL! as NSURL
    }
}
