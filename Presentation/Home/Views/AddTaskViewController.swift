//
//  AddTaskViewController.swift
//  TaskTracker
//
//  Created by Ground 4 on 24/03/26.
//

import UIKit
import UniformTypeIdentifiers

class AddTaskViewController: BaseViewController,UITextViewDelegate {
    
    // MARK: - ViewModel
    let viewModel = AddTaskViewModel()
    private let categoryViewModel = CategoryViewModel()
    var taskToEdit: TaskItem?
    var isEditMode: Bool = false
    let homeviewModel = HomeViewModel()
    var categoryName: String = ""
    var selectedCategoryName: String?
    var selectedCategoryColorHex: String?
    private let maxAttachments = 3
    
    // MARK: - Outlets
    @IBOutlet weak var plusButton: UIButton!
    @IBOutlet weak var titleTextField: UITextField!
    @IBOutlet weak var dateButton: UIButton!
    @IBOutlet weak var timeButton: UIButton!
    @IBOutlet weak var statusButton: UIButton!
    @IBOutlet weak var notesTextView: UITextView!
    @IBOutlet weak var attachmentButton: UIButton!
    @IBOutlet weak var attachmentSectionStack: UIStackView!
    @IBOutlet weak var reminderSwitch: UISwitch!
    @IBOutlet weak var reminderTimeButton: UIButton!
    @IBOutlet weak var createTaskButton: UIButton!
    @IBOutlet weak var selectCategoryButton: UIButton!
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
//        categoryViewModel.loadCategories()
        categoryViewModel.loadAPICategories()
        if isEditMode {
            title = "Edit Task"
            createTaskButton.setTitle("Update Task", for: .normal)
            populateTaskData()
        }
       
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        showStatusPicker()
        view.backgroundColor = .systemBackground
        title = "New Task"
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "arrow.left"),
            style: .plain,
            target: self,
            action: #selector(backTapped)
        )
        styleAddButton(plusButton)
        styleTitleTextField()
        addLeftPadding(to: titleTextField)
        styleTextView()
        styleAttachmentButton(attachmentButton)
        setupCreateButton()
        setupReminderUI()
        
        // Date & Time
        dateButton.layer.borderColor = UIColor.systemGray5.cgColor
        timeButton.layer.borderColor = UIColor.systemGray5.cgColor
        styleInputButton(timeButton, title: "--:--", icon: "clock")
        
        // Date default title
        let now = Date()
        viewModel.dueDate = now
        styleInputButton(dateButton, title: formatDate(now), icon: "calendar")
        
        // Status & Category
        styleInputButton(statusButton, title: "Pending", icon: "chevron.down")
        styleInputButton(selectCategoryButton, title: "Select Category", icon: "chevron.down")
    }
    
    // MARK: - Bindings
    private func setupBindings() {
        // existing bindings stay
        viewModel.onAttachmentUpdated = { [weak self] in
            self?.updateAttachmentUI()
        }
        viewModel.onReminderChanged = { [weak self] isEnabled in
            self?.reminderTimeButton.isEnabled = isEnabled
            self?.reminderTimeButton.alpha = isEnabled ? 1.0 : 0.5
        }
        viewModel.onFormValidityChanged = { [weak self] isValid in
            self?.createTaskButton.isEnabled = isValid
            self?.createTaskButton.alpha = isValid ? 1.0 : 0.5
        }
        viewModel.onTaskCreated = { [weak self] in
            NotificationCenter.default.post(
                name: NSNotification.Name("TaskCreated"),
                object: nil
            )
            self?.dismiss(animated: true)
        }
        viewModel.onTaskUpdated = { [weak self] in
            guard let self = self else { return }

            NotificationCenter.default.post(
                name: NSNotification.Name("TaskCreated"),
                object: nil
            )

            DispatchQueue.main.async {
                NotificationCenter.default.post(name: NSNotification.Name("TaskCreated"), object: nil)

                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let sceneDelegate = windowScene.delegate as? SceneDelegate,
                   let window = sceneDelegate.window {

                    let storyboard = UIStoryboard(name: "Main", bundle: nil)
                    let tabBar = storyboard.instantiateViewController(withIdentifier: "MainTabBarController")

                    window.rootViewController = tabBar
                    window.makeKeyAndVisible()
                }
            }
        }
        
        // ADD THIS — fires every time categories reload from API
        categoryViewModel.onAPIcategoriesLoaded = { [weak self] in
            guard let self = self else { return }
            print("✅ API categories reloaded: \(self.categoryViewModel.apiCategories.count)")
        }
    }
    
    // MARK: - IBActions
    @objc func backTapped() {
        dismiss(animated: true)
    }
    
    @IBAction func plusButtonTapped(_ sender: Any) {
        openAddCategory()
    }
    
    @IBAction func selectCategoryTapped(_ sender: Any) {
        showCategoryPicker()
    }

    
    @IBAction func dateButtonTapped(_ sender: Any) {
        showDatePicker()
    }
    
    @IBAction func timeButtonTapped(_ sender: Any) {
        showTimePicker()
    }
    
    @IBAction func attachmentTapped(_ sender: Any) {
        let total = viewModel.existingAttachments.count + viewModel.newAttachments.count

        if total >= maxAttachments {
            showAttachmentLimitAlert()
            return
        }
        showAttachmentOptions()
    }
    
    @IBAction func reminderSwitchChanged(_ sender: UISwitch) {
        viewModel.setReminderEnabled(sender.isOn)
    }
    
    @IBAction func reminderTimeTapped(_ sender: UIButton) {
        showPickerAlert(
            title: "Select Reminder",
            mode: .dateAndTime,
            sourceView: sender,
            existingDate: viewModel.reminderTime
        ) { [weak self] date in
            guard let self = self else { return }
            self.viewModel.reminderTime = date
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            self.reminderTimeButton.setTitle(formatter.string(from: date), for: .normal)
        }
    }
    
    @IBAction func createTaskTapped(_ sender: UIButton) {
        if let errorMessage = validateForm() {
            showAlert(message: errorMessage)
            return
        }
        
//        let notesText = notesTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)
//        viewModel.notes = (notesText == "Add notes..." || notesText.isEmpty) ? nil : notesText
        
        if isEditMode {
            print("i am create task and i am tapped in edit mode")
            viewModel.updateTask()
        } else {
            print("i am create task and i am tapped in creating mode")
            viewModel.createTask()
        }
    }
    
    @IBAction func titleTextFieldChanged(_ sender: UITextField) {
        viewModel.title = sender.text ?? ""
        viewModel.updateFormState()
    }
    
    // MARK: - Styling Helpers
    private func styleAddButton(_ button: UIButton) {
        button.layer.borderColor = UIColor.systemGray5.cgColor
    }
    
    private func styleTitleTextField() {
        let borderColor = UIColor(hex: "dadadb")?.cgColor
        titleTextField.layer.borderWidth = 0.5
        titleTextField.layer.cornerRadius = 8.0
        titleTextField.layer.borderColor = borderColor
        titleTextField.backgroundColor = .systemBackground
        
    }
    
    private func addLeftPadding(to textField: UITextField) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 44))
        textField.leftView = paddingView
        textField.leftViewMode = .always
    }
    
    func styleInputButton(_ button: UIButton, title: String, icon: String) {
        
        var config = UIButton.Configuration.filled()
        config.title = title
        config.baseBackgroundColor = .systemBackground
        config.baseForegroundColor = .label
        config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12)
        
        // 🔥 CONDITION FOR DROPDOWNS
        if button == selectCategoryButton || button == statusButton {
            config.image = UIImage(systemName: "chevron.down")
            config.imagePlacement = .trailing   // 👉 move arrow to right
            config.imagePadding = 8
            
            // 👉 IMPORTANT for left text alignment
            config.titleAlignment = .leading
            button.contentHorizontalAlignment = .fill
        } else {
            // 👉 normal buttons (date, time etc.)
            config.image = UIImage(systemName: icon)
            config.imagePlacement = .leading
            config.imagePadding = 8
        }
        
        button.configuration = config
        
        // ✅ BORDER (correct place)
        button.backgroundColor = .systemBackground
        button.layer.borderColor = UIColor(hex: "#dadadb")?.cgColor
        button.layer.borderWidth = 1
        button.layer.cornerRadius = 12
    }
    
    private func styleTextView() {
        notesTextView.backgroundColor = .systemBackground
        notesTextView.layer.cornerRadius = 8
        notesTextView.layer.borderWidth = 0.5
        notesTextView.layer.borderColor = UIColor.systemGray5.cgColor
        notesTextView.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        notesTextView.font = UIFont.systemFont(ofSize: 14)
        notesTextView.textColor = .tertiaryLabel
        notesTextView.text = "Add notes..."
        notesTextView.delegate = self
    }
    
    func styleAttachmentButton(_ button: UIButton, title: String = "Add Attachment") {
        
        var config = UIButton.Configuration.plain()
        config.title = title
        config.baseBackgroundColor = .systemBackground
        config.baseForegroundColor = .label
        config.image = UIImage(systemName: "paperclip")
        config.imagePlacement = .leading
        config.imagePadding = 8
        config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12)
        
        button.configuration = config
        button.backgroundColor = .systemBackground
        // ✅ Border (correct way)
        button.layer.cornerRadius = 8
        button.layer.borderWidth = 0.5
        button.layer.borderColor = UIColor(hex: "#dadadb")?.cgColor
    }
    
    private func setupCreateButton() {
        var config = UIButton.Configuration.filled()
        config.title = "Create Task"
        createTaskButton.isEnabled = false
        createTaskButton.alpha = 0.5
    }
    
    private func setupReminderUI() {
        var config = UIButton.Configuration.filled()
        config.title = "Select time"
        reminderTimeButton.isEnabled = false
        reminderTimeButton.alpha = 0.5
    }
    
    // MARK: - Reusable Picker Builder
    // All date/time pickers share identical setup — extracted into one method
    // Only title, mode, sourceView and the onDone action differ
    private func showPickerAlert(
        title: String,
        mode: UIDatePicker.Mode,
        sourceView: UIView,
        existingDate: Date? = nil,
        onDone: @escaping (Date) -> Void
    ) {
        let picker = UIDatePicker()
        picker.datePickerMode = mode
        picker.preferredDatePickerStyle = .wheels
        if let existing = existingDate { picker.date = existing }
        if mode == .date { picker.minimumDate = Date() }

        let alert = UIAlertController(
            title: title,
            message: "\n\n\n\n\n\n\n\n",
            preferredStyle: .actionSheet
        )
        alert.view.addSubview(picker)
        picker.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            picker.leadingAnchor.constraint(equalTo: alert.view.leadingAnchor, constant: 8),
            picker.trailingAnchor.constraint(equalTo: alert.view.trailingAnchor, constant: -8),
            picker.topAnchor.constraint(equalTo: alert.view.topAnchor, constant: 40),
            picker.heightAnchor.constraint(equalToConstant: 180)
        ])

        let done = UIAlertAction(title: "Done", style: .default) { _ in
            onDone(picker.date)
        }
        alert.addAction(done)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        if let popover = alert.popoverPresentationController {
            popover.sourceView = sourceView
            popover.sourceRect = sourceView.bounds
        }
        present(alert, animated: true)
    }
    
    // MARK: - Category
    private func openAddCategory() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "AddCategoryViewController"
        ) as? AddCategoryViewController else { return }
        
        vc.modalPresentationStyle = .overFullScreen
        
        // ✅ USE onCategoryCreated — this is what AddCategoryVC actually calls
        vc.onCategoryCreated = { [weak self] in
            guard let self = self else { return }

            let createdName = vc.categoryTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)

            self.categoryViewModel.onAPIcategoriesLoaded = { [weak self] in
                guard let self = self else { return }

                guard let name = createdName else { return }

                // ✅ FIND BY NAME instead of .last
                if let category = self.categoryViewModel.apiCategories.first(where: {
                    $0.name.lowercased() == name.lowercased()
                }) {

                    self.styleInputButton(
                        self.selectCategoryButton,
                        title: category.name,
                        icon: "folder"
                    )

                    self.viewModel.categoryId = category.categoryid
                    self.viewModel.updateFormState()

                    print("✅ Auto-selected: \(category.name)")
                }

                self.categoryViewModel.onAPIcategoriesLoaded = nil
            }

            self.categoryViewModel.loadAPICategories()
        }
        
        present(vc, animated: false)
    }
    private func selectNewlyCreatedCategory(name: String) {

        let categories = categoryViewModel.apiCategories

        guard let category = categories.first(where: {
            $0.name.lowercased() == name.lowercased()
        }) else { return }

        // Update UI
        styleInputButton(selectCategoryButton, title: category.name, icon: "folder")

        // Update ViewModel
        viewModel.categoryId = category.categoryid

        viewModel.updateFormState()

        print("✅ Auto-selected new category")
    }
    
    private func showCategoryPicker() {

        let alert = UIAlertController(
            title: "Select Category",
            message: nil,
            preferredStyle: .actionSheet
        )

        let categories = categoryViewModel.apiCategories

        if categories.isEmpty {

            let empty = UIAlertAction(
                title: "No categories yet — tap + to add one",
                style: .default,
                handler: nil
            )
            empty.isEnabled = false
            alert.addAction(empty)

        } else {

            for category in categories {

                let action = UIAlertAction(
                    title: category.name,
                    style: .default
                ) { [weak self] _ in

                    guard let self = self else { return }

                    // UI update
                    self.styleInputButton(
                        self.selectCategoryButton,
                        title: category.name,
                        icon: "folder"
                    )

                    // ⚠️ IMPORTANT FIX (String → Int)
                    self.viewModel.categoryId = category.categoryid

                    print("📂 categoryId set to: \(String(describing: self.viewModel.categoryId))")

                    self.viewModel.updateFormState()
                }

                alert.addAction(action)
            }
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        if let popover = alert.popoverPresentationController {
            popover.sourceView = selectCategoryButton
            popover.sourceRect = selectCategoryButton.bounds
        }

        present(alert, animated: true)
    }
    
    // MARK: - Status
    private func showStatusPicker() {
        let statuses: [(title: String, icon: String, color: UIColor)] = [
            ("Pending",   "clock",            .systemOrange),
            ("Ongoing",   "pencil",           .systemBlue),
            ("Completed", "checkmark.circle", .systemGreen)
        ]
        
        let actions = statuses.map { status in
            UIAction(
                title: status.title,
                image: UIImage(systemName: status.icon)
            ) { [weak self] _ in
                guard let self = self else { return }
                
                // Update button appearance to match TaskDetail style
                self.styleInputButton(
                    self.statusButton,
                    title: status.title,
                    icon: status.icon
                )

                self.statusButton.tintColor = status.color
                
                // Update ViewModel
                self.viewModel.status = status.title
                self.viewModel.updateFormState()
            }
        }
        
        statusButton.menu = UIMenu(title: "Select Status", children: actions)
        statusButton.showsMenuAsPrimaryAction = true
    }
    
    // MARK: - Date & Time
    private func showDatePicker() {
        showPickerAlert(title: "Select Due Date", mode: .date, sourceView: dateButton) { [weak self] date in
            guard let self = self else { return }
            self.viewModel.dueDate = date
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            self.styleInputButton(self.dateButton, title: formatter.string(from: date), icon: "calendar")
        }
    }
    
    private func showTimePicker() {
        showPickerAlert(title: "Select Due Time", mode: .time, sourceView: timeButton) { [weak self] date in
            guard let self = self else { return }
            self.viewModel.dueTime = date
            let formatter = DateFormatter()
            formatter.dateStyle = .none
            formatter.timeStyle = .short
            self.styleInputButton(self.timeButton, title: formatter.string(from: date), icon: "clock")
        }
    }
}

// MARK: - TextView & TextField Delegate
extension AddTaskViewController: UITextFieldDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == "Add notes..." {
            textView.text = ""
            textView.textColor = .label
        }
    }
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            textView.text = "Add notes..."
            textView.textColor = .tertiaryLabel
        }
    }
    func textViewDidChange(_ textView: UITextView) {
        let text = textView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        viewModel.notes = text.isEmpty || text == "Add notes..." ? nil : text
    }
  
    
}

// MARK: - Attachment (Document & Image Picker)
extension AddTaskViewController: UIDocumentPickerDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    private func showAttachmentOptions() {
        let alert = UIAlertController(title: "Add Attachment", message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Photo Library", style: .default) { [weak self] _ in
            self?.openPhotoLibrary()
        })
        alert.addAction(UIAlertAction(title: "Files", style: .default) { [weak self] _ in
            self?.openFilePicker()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let popover = alert.popoverPresentationController {
            popover.sourceView = attachmentButton
            popover.sourceRect = attachmentButton.bounds
        }
        present(alert, animated: true)
    }
    
    private func openPhotoLibrary() {
        let total = viewModel.existingAttachments.count + viewModel.newAttachments.count

        if total >= maxAttachments {
            showAttachmentLimitAlert()
            return
        }
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = self
        present(picker, animated: true)
    }
    
    private func openFilePicker() {
        let total = viewModel.existingAttachments.count + viewModel.newAttachments.count

        if total >= maxAttachments {
            showAttachmentLimitAlert()
            return
        }
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.pdf, .png, .jpeg])
        picker.delegate = self
        picker.allowsMultipleSelection = false
        present(picker, animated: true)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        dismiss(animated: true)
        guard let image = info[.originalImage] as? UIImage,
              let data = image.jpegData(compressionQuality: 0.8) else { return }
        
        let fileName = "photo_\(Int(Date().timeIntervalSince1970)).jpg"

        viewModel.addAttachment(
            name: fileName,
            data: data,
            mimeType: "image/jpeg"
        )
    }
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }
        guard url.startAccessingSecurityScopedResource() else { return }
        defer { url.stopAccessingSecurityScopedResource() }
        guard let data = try? Data(contentsOf: url) else { return }
        let ext = url.pathExtension.lowercased()

        let mimeType: String
        switch ext {
        case "pdf": mimeType = "application/pdf"
        case "jpg", "jpeg": mimeType = "image/jpeg"
        case "png": mimeType = "image/png"
        default: mimeType = "application/octet-stream"
        }
        viewModel.addAttachment(
            name: url.lastPathComponent,
            data: data,
            mimeType: mimeType
        )
    }
    
    private func updateAttachmentUI() {

        // remove old UI
        attachmentSectionStack.arrangedSubviews
            .filter { $0.tag == 999 }
            .forEach {
                attachmentSectionStack.removeArrangedSubview($0)
                $0.removeFromSuperview()
            }

        // 🔥 Combine existing + new
        let existing = viewModel.existingAttachments.map { ($0, true) }   // (name, isExisting)
        let new = viewModel.newAttachments.map { ($0.name, false) }

        let allAttachments = existing + new

        for (index, item) in allAttachments.enumerated() {

            let name = item.0

            let container = UIStackView()
            container.axis = .horizontal
            container.spacing = 8
            container.alignment = .fill
            container.tag = 999

            // Label
            let label = UILabel()
            label.text = "📎 \(name)"
            label.font = UIFont.systemFont(ofSize: 13)
            label.textColor = .secondaryLabel

            // Delete Button
            let deleteButton = UIButton(type: .system)
            deleteButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
            deleteButton.tintColor = .systemRed
            deleteButton.tag = index   // 🔥 IMPORTANT (combined index)

            deleteButton.addTarget(self, action: #selector(removeAttachmentTapped(_:)), for: .touchUpInside)

            label.setContentHuggingPriority(.defaultLow, for: .horizontal)
            deleteButton.setContentHuggingPriority(.required, for: .horizontal)

            container.addArrangedSubview(label)
            container.addArrangedSubview(deleteButton)

            attachmentSectionStack.addArrangedSubview(container)
        }
    }
    @objc private func removeAttachmentTapped(_ sender: UIButton) {
        let index = sender.tag
        let total = viewModel.existingAttachments.count + viewModel.newAttachments.count

        guard index < total else { return }

        viewModel.removeAttachment(at: index)
    }
}
extension AddTaskViewController {
    private func populateTaskData() {
        guard let task = taskToEdit else { return }
        
        // ✅ TITLE
        
        titleTextField.text = task.title
        viewModel.title = task.title
        
        // ✅ NOTES
        notesTextView.text = task.notes
        viewModel.notes = task.notes
        
        // ✅ DATE & TIME
        if let date = parseDate(task.dueOn) {
            viewModel.dueDate = date
            viewModel.dueTime = date
            
            // Use your custom function which now handles the UTC lock
            let formattedDate = formatDate(date)
            
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateStyle = .none
            formatter.timeStyle = .short
            // IMPORTANT: Lock this to UTC so it doesn't add +5:30 (IST)
            formatter.timeZone = .current

            let formattedTime = formatter.string(from: date)
            
            print("addtaks vc formatted date: \(formattedDate)")
            print("addtask vc formatted time: \(formattedTime)")
            
            styleInputButton(dateButton, title: formattedDate, icon: "calendar")
            styleInputButton(timeButton, title: formattedTime, icon: "clock")
        }

        
        // ✅ STATUS
        let statusText: String
        switch task.status {
        case 1: statusText = "Pending"
        case 2: statusText = "Ongoing"
        case 3: statusText = "Completed"
        default: statusText = "Pending"
        }
        
        styleInputButton(statusButton, title: statusText, icon: "chevron.down")
        viewModel.status = statusText   // 🔥 IMPORTANT
        
        if let attachments = task.attachments {
            viewModel.existingAttachments = attachments.compactMap { $0.fileName }
            viewModel.onAttachmentUpdated?()
        }
        
        
        // ✅ CATEGORY
        viewModel.categoryId = task.categoryid
        self.styleInputButton(
            self.selectCategoryButton,
            title: selectedCategoryName ?? "Select Category",
            icon: "folder"
        )
        
        // ✅ TASK ID
        viewModel.taskId = task.taskid
        
        // ✅ EDIT MODE
        viewModel.isEditMode = true
        
        if task.remindFlag,
           let reminder = task.remindOn,
           let reminderDate = parseDate(reminder) {
            
            // ✅ Turn ON switch
            reminderSwitch.isOn = true
            
            // ✅ Update ViewModel
            viewModel.setReminderEnabled(true)
            viewModel.reminderTime = reminderDate
            
            // ✅ Update UI
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            
            reminderTimeButton.setTitle(
                formatter.string(from: reminderDate),
                for: .normal
            )
            
        } else {
            
            // ❌ Turn OFF switch
            reminderSwitch.isOn = false
            
            viewModel.setReminderEnabled(false)
            viewModel.reminderTime = nil
            
            reminderTimeButton.setTitle("Select time", for: .normal)
        }
        
        // 🔥 MOST IMPORTANT LINE
        viewModel.updateFormState()
    }
    private func parseDate(_ dateString: String) -> Date? {
        // 1. Try ISO8601 Format (Handles "T" and "Z" automatically)
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let date = isoFormatter.date(from: dateString) {
            print("Parsed ISO Date: \(date)")
            return date
        }

        // 2. Try Normal Format fallback
        let normalFormatter = DateFormatter()
        normalFormatter.locale = Locale(identifier: "en_US_POSIX")
        normalFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        normalFormatter.timeZone = TimeZone(secondsFromGMT: 0) // Assume input is UTC
        
        if let date = normalFormatter.date(from: dateString) {
            print("Parsed Normal Date: \(date)")
            return date
        }

        print("Failed to parse date: \(dateString)")
        return nil
    }


    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MMM d"
        formatter.timeZone = TimeZone(secondsFromGMT: 0) // Keep in UTC to avoid IST shift
        
        let result = formatter.string(from: date)
        print("Formatted Date: \(result)")
        return result
    }

    private func formatDueTime(_ date: Date) -> String {
        // For relative checks (Today/Tomorrow), we use a UTC calendar
        // to match our fixed timezone logic
        var calendar = Calendar.current
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "h:mm a"
        formatter.timeZone = TimeZone(secondsFromGMT: 0) // Keep in UTC
        
        let timeString = formatter.string(from: date)
        
        if calendar.isDateInToday(date) {
            return timeString
        } else if calendar.isDateInTomorrow(date) {
            return timeString
        } else if calendar.isDateInYesterday(date) {
            return timeString
        } else {
            let dayFormatter = DateFormatter()
            dayFormatter.locale = Locale(identifier: "en_US_POSIX")
            dayFormatter.dateFormat = "MMM d"
            dayFormatter.timeZone = TimeZone(secondsFromGMT: 0)
            
            let result = "Due \(dayFormatter.string(from: date)) at \(timeString)"
            print("Formatted Due Time: \(result)")
            return result
        }
    }

    private func showAttachmentLimitAlert() {
        let alert = UIAlertController(
            title: "Limit Reached",
            message: "You can add up to 3 attachments only.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
extension AddTaskViewController {
    private func validateForm() -> String? {
        
//        if viewModel.categoryId == nil {
//            return "Please select a category"
//        }
        
//        if viewModel.title.trimmingCharacters(in: .whitespaces).isEmpty {
//            return "Please enter task title"
//        }
        
//        if viewModel.dueDate == nil {
//            return "Please select due date"
//        }
        
        if viewModel.dueTime == nil {
            return "Please select due time"
        }
        
//        if viewModel.remindFlag && viewModel.reminderTime == nil {
//            return "Please select reminder time"
//        }
        
        return nil
    }
    private func showAlert(message: String) {
        let alert = UIAlertController(
            title: "Missing Information",
            message: message,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
