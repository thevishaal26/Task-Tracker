import UIKit

class HomeViewController: BaseViewController{

    @IBOutlet weak var tableView: UITableView!

    var viewModel: HomeViewModel!
    // Add as a property alongside other properties
    private let categoryFilterViewModel = CategoryViewModel()
    // MARK: - UI Components
    private let calendarIcon: UIImageView = {
        let image = UIImageView()
        image.image = UIImage(systemName: "calendar")
        image.tintColor = .label
        image.translatesAutoresizingMaskIntoConstraints = false
        return image
    }()

    private let dayLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let fullDateLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let dateStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 2
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    private let statusButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "All Status"
        config.baseBackgroundColor = .secondarySystemBackground
        config.baseForegroundColor = .label
        config.image = UIImage(systemName: "chevron.down")
        config.imagePlacement = .trailing
        config.imagePadding = 8
        config.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12)
        let button = UIButton(configuration: config)
        button.layer.cornerRadius = 10
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let categoryButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "All Category"
        config.baseBackgroundColor = .secondarySystemBackground
        config.baseForegroundColor = .label
        config.image = UIImage(systemName: "chevron.down")
        config.imagePlacement = .trailing
        config.imagePadding = 8
        config.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12)
        let button = UIButton(configuration: config)
        button.layer.cornerRadius = 10
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let addButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(systemName: "plus"), for: .normal)
        button.tintColor = .white
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 28
        button.translatesAutoresizingMaskIntoConstraints = false
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.2
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 6
        return button
    }()

    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.text = "No Tasks Yet"
        label.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        return label
    }()

    // MARK: - Lifecycle
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.loadCategories()
            viewModel.loadAllTasks()
        categoryFilterViewModel.loadAPICategories()
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // Show it again so the next VC in the stack has it visible
        self.navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        setCurrentDate()
        setupStatusMenu()
        setupCategoryMenu()
        setupBindings()
        bindViewModel()
        addButton.addTarget(self, action: #selector(addTaskTapped), for: .touchUpInside)

        // Date tap
        dateStackView.isUserInteractionEnabled = true
        dateStackView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(dateSectionTapped)))
        calendarIcon.isUserInteractionEnabled = true
        calendarIcon.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(dateSectionTapped)))

        viewModel.loadAllTasks()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleTaskCreated),
            name: NSNotification.Name("TaskCreated"),
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleCategoryUpdate),
            name: .categoriesUpdated,
            object: nil
        )
        
    }
    @objc private func handleCategoryUpdate() {
        print("🔄 Categories updated → Reloading Home + Category Menu")
        categoryFilterViewModel.loadAPICategories()   // ← triggers onAPIcategoriesLoaded → rebuildCategoryMenu
        viewModel.loadCategories()
        viewModel.loadAllTasks()
        tableView.reloadData()
    }
    
    private func bindViewModel() {

        viewModel.onTasksUpdated = { [weak self] tasks in
            guard let self = self else { return }

            print("🏠 HomeVC received task update: \(tasks.count)")

            // update your UI here (table reload, sections refresh etc.)
            DispatchQueue.main.async {
                // self.tableView.reloadData()
            }
        }
    }
    @objc private func handleTaskCreated() {
        viewModel.loadAllTasks()
        print("✅ Home reloaded after task created")
    }

    // MARK: - Bindings
    private func setupBindings() {
        viewModel.onOverdueTasksUpdated = { [weak self] in
            self?.tableView.reloadData()
            self?.updateEmptyState()
        }
        viewModel.onTodayTasksUpdated = { [weak self] in
            self?.tableView.reloadData()
            self?.updateEmptyState()
        }
        viewModel.onTomorrowTasksUpdated = { [weak self] in
            self?.tableView.reloadData()
            self?.updateEmptyState()
        }
        viewModel.onError = { message in
            print("❌ \(message)")
        }
    }

    // MARK: - Date Setup
    private func setCurrentDate() {
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "EEEE"
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMMM d, yyyy"
        let currentDate = Date()
        dayLabel.text = dayFormatter.string(from: currentDate)
        fullDateLabel.text = dateFormatter.string(from: currentDate)
    }

    // MARK: - Logout
    @objc func logoutTapped() {
        // Clear session cookie
        if let cookies = HTTPCookieStorage.shared.cookies {
            cookies.forEach { HTTPCookieStorage.shared.deleteCookie($0) }
        }
        KeychainHelper.shared.deleteToken()
        if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
            sceneDelegate.switchToAuth()
        }
    }

    // MARK: - UI Setup
    private func setupUI() {
        view.addSubview(calendarIcon)
        view.addSubview(dateStackView)
        dateStackView.addArrangedSubview(dayLabel)
        dateStackView.addArrangedSubview(fullDateLabel)
        view.addSubview(statusButton)
        view.addSubview(categoryButton)
        view.addSubview(addButton)
        view.addSubview(emptyLabel)

        NSLayoutConstraint.activate([
            calendarIcon.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            calendarIcon.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            calendarIcon.widthAnchor.constraint(equalToConstant: 20),
            calendarIcon.heightAnchor.constraint(equalToConstant: 20),

            dateStackView.leadingAnchor.constraint(equalTo: calendarIcon.trailingAnchor, constant: 8),
            dateStackView.centerYAnchor.constraint(equalTo: calendarIcon.centerYAnchor),


            statusButton.topAnchor.constraint(equalTo: calendarIcon.bottomAnchor, constant: 16),
            statusButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            statusButton.trailingAnchor.constraint(equalTo: categoryButton.leadingAnchor, constant: -10),
            statusButton.heightAnchor.constraint(equalToConstant: 36),

            categoryButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            categoryButton.leadingAnchor.constraint(equalTo: statusButton.trailingAnchor, constant: 10),
            categoryButton.centerYAnchor.constraint(equalTo: statusButton.centerYAnchor),
            categoryButton.heightAnchor.constraint(equalToConstant: 36),
            categoryButton.widthAnchor.constraint(equalTo: statusButton.widthAnchor),

            tableView.topAnchor.constraint(equalTo: statusButton.bottomAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            addButton.widthAnchor.constraint(equalToConstant: 56),
            addButton.heightAnchor.constraint(equalToConstant: 56),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),

            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemBackground
        tableView.register(TaskCardCell.self, forCellReuseIdentifier: TaskCardCell.identifier)
    }

    // MARK: - Menus
    private func setupStatusMenu() {
        let allStatus = UIAction(title: "All Status") { _ in
            self.statusButton.setTitle("All Status", for: .normal)
            self.viewModel.updateStatusFilter(nil)
        }
        let pending = UIAction(title: "Pending") { _ in
            self.statusButton.setTitle("Pending", for: .normal)
            self.viewModel.updateStatusFilter(1)
        }
        let ongoing = UIAction(title: "Ongoing") { _ in
            self.statusButton.setTitle("Ongoing", for: .normal)
            self.viewModel.updateStatusFilter(2)
        }
        let completed = UIAction(title: "Completed") { _ in
            self.statusButton.setTitle("Completed", for: .normal)
            self.viewModel.updateStatusFilter(3)
        }
        statusButton.menu = UIMenu(children: [allStatus, pending, ongoing, completed])
        statusButton.showsMenuAsPrimaryAction = true
    }
    private func setupCategoryMenu() {
        // Build menu from current categories
        rebuildCategoryMenu()
        
        // Rebuild whenever categories change
        categoryFilterViewModel.onAPIcategoriesLoaded = { [weak self] in
            self?.rebuildCategoryMenu()
        }
    }

    private func rebuildCategoryMenu() {
        var actions: [UIAction] = [
            UIAction(title: "All Category") { [weak self] _ in
                self?.categoryButton.setTitle("All Category", for: .normal)
                self?.viewModel.updateCategoryFilter(nil)
                self?.tableView.reloadData()
            }
        ]
        
        for category in categoryFilterViewModel.apiCategories {
            let action = UIAction(title: category.name) { [weak self] _ in
                self?.categoryButton.setTitle(category.name, for: .normal)
                self?.viewModel.updateCategoryFilter(category.categoryid)
                self?.tableView.reloadData()
            }
            actions.append(action)
        }
        
        categoryButton.menu = UIMenu(children: actions)
        categoryButton.showsMenuAsPrimaryAction = true
        print("✅ Category menu rebuilt with \(categoryFilterViewModel.apiCategories.count) categories")
    }

    // MARK: - Helpers
    private func updateEmptyState() {
        let isEmpty = viewModel.overdueTasks.isEmpty &&
                      viewModel.todayTasks.isEmpty &&
                      viewModel.tomorrowTasks.isEmpty
        emptyLabel.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }

    private func formatTime(_ date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }

    private func formatAPITime(_ dateString: String) -> String {
        // 1. Parse the ISO string from the backend (UTC)
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        // If ISO parsing fails, fallback to standard DateFormatter
        var date: Date? = isoFormatter.date(from: dateString)
        
        if date == nil {
            let fallbackFormatter = DateFormatter()
            fallbackFormatter.locale = Locale(identifier: "en_US_POSIX")
            fallbackFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            fallbackFormatter.timeZone = TimeZone(secondsFromGMT: 0)
            date = fallbackFormatter.date(from: dateString)
        }
        
        guard let finalDate = date else { return "" }
        
        // 2. Format for Display (This converts UTC -> Local automatically)
        let outputFormatter = DateFormatter()
        outputFormatter.locale = Locale(identifier: "en_US_POSIX")
        outputFormatter.dateFormat = "h:mm a"
        outputFormatter.timeZone = .current  // <--- This is the "Magic": it shifts 06:30 UTC to 12:00 IST
        
        let result = outputFormatter.string(from: finalDate)
        return result
    }



    private func getStatusText(_ status: Int16) -> String {
        switch status {
        case 1: return "Pending"
        case 2: return "Ongoing"
        case 3: return "Completed"
        default: return "Unknown"
        }
    }

    // MARK: - Actions
//    @objc private func toggleTheme() {
//        if overrideUserInterfaceStyle == .dark {
//            overrideUserInterfaceStyle = .light
//            themeButton.setImage(UIImage(systemName: "moon"), for: .normal)
//        } else {
//            overrideUserInterfaceStyle = .dark
//            themeButton.setImage(UIImage(systemName: "sun.max"), for: .normal)
//        }
//    }

    @objc private func addTaskTapped() {
        let storyboard = UIStoryboard(name: "AddTask", bundle: nil)
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "AddTaskViewController"
        ) as? AddTaskViewController else { return }
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }
}

// MARK: - TableView
extension HomeViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let task: TaskItem
        switch indexPath.section {
        case 0: task = viewModel.overdueTasks[indexPath.row]
        case 1: task = viewModel.todayTasks[indexPath.row]
        case 2: task = viewModel.tomorrowTasks[indexPath.row]
        default: return
        }
        openTaskDetail(task: task)
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 3
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return viewModel.overdueTasks.count
        case 1: return viewModel.todayTasks.count
        case 2: return viewModel.tomorrowTasks.count
        default: return 0
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: TaskCardCell.identifier,
            for: indexPath
        ) as! TaskCardCell

        switch indexPath.section {
        case 0:
            let task = viewModel.overdueTasks[indexPath.row]
            cell.configure(
                title: task.title,
                time: formatAPITime(task.dueOn),
                category: viewModel.categoryName(for: task.categoryid),
                status: getStatusText(Int16(task.status)),
                categoryColor: UIColor(hex: viewModel.categoryColor(for: task.categoryid)) ?? .systemGray
            )
        case 1:
            let task = viewModel.todayTasks[indexPath.row]
            cell.configure(
                title: task.title,
                time: formatAPITime(task.dueOn),
                category: viewModel.categoryName(for: task.categoryid),
                status: getStatusText(Int16(task.status)),
                categoryColor: UIColor(hex: viewModel.categoryColor(for: task.categoryid)) ?? .systemGray
            )
        case 2:
            let task = viewModel.tomorrowTasks[indexPath.row]
            cell.configure(
                title: task.title,
                time: formatAPITime(task.dueOn),
                category: viewModel.categoryName(for: task.categoryid),
                status: getStatusText(Int16(task.status)),
                categoryColor: UIColor(hex: viewModel.categoryColor(for: task.categoryid)) ?? .systemGray
            )
        default:
            break
        }
        return cell
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let counts = [
            viewModel.overdueTasks.count,
            viewModel.todayTasks.count,
            viewModel.tomorrowTasks.count
        ]
        let titles = ["OVERDUE", "TODAY", "TOMORROW"]

        // Hide header if section is empty
        guard counts[section] > 0 else { return nil }

        let container = UIView()
        container.backgroundColor = .systemBackground

        let label = UILabel()
        label.text = "\(titles[section]) (\(counts[section]))"
        label.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            label.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        return container
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        let counts = [
            viewModel.overdueTasks.count,
            viewModel.todayTasks.count,
            viewModel.tomorrowTasks.count
        ]
        return counts[section] > 0 ? 36 : 0
    }
}

// MARK: - Date Selection
extension HomeViewController {

    @objc func dateSectionTapped() {
        showDatePicker()
    }

    private func showDatePicker() {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .wheels
        picker.date = viewModel.selectedDate

        let alert = UIAlertController(
            title: "Select Date",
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

        let done = UIAlertAction(title: "Done", style: .default) { [weak self] _ in
            guard let self = self else { return }
            self.viewModel.selectDate(picker.date)
            self.updateDateDisplay(picker.date)
            // Reload tasks for new date
            self.viewModel.loadAllTasks()
        }

        alert.addAction(done)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        if let popover = alert.popoverPresentationController {
            popover.sourceView = dateStackView
            popover.sourceRect = dateStackView.bounds
        }
        present(alert, animated: true)
    }

    private func updateDateDisplay(_ date: Date) {
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "EEEE"
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMMM d, yyyy"
        dayLabel.text = dayFormatter.string(from: date)
        fullDateLabel.text = dateFormatter.string(from: date)
    }
}
extension HomeViewController {
    func openTaskDetail(task: TaskItem) {
        let storyboard = UIStoryboard(name: "TaskDetail", bundle: nil)
        let vc = storyboard.instantiateViewController(
            withIdentifier: "TaskDetailViewController"
        ) as! TaskDetailViewController
        vc.task = task
        vc.categoryName = viewModel.categoryName(for: task.categoryid)
        vc.categoryColorHex = viewModel.categoryColor(for: task.categoryid)
        vc.onTaskDeleted = { [weak self] in
            self?.viewModel.loadAllTasks()
        }
        vc.hidesBottomBarWhenPushed = true 
        navigationController?.pushViewController(vc, animated: true)
    }
}
