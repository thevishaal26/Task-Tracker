//
//  ReminderViewController.swift
//  TaskTracker
//
//  Created by Ground 4 on 08/04/26.
//

import UIKit

class ReminderViewController: BaseViewController {
    var viewModel: HomeViewModel?
    private var reminderTasks: [TaskItem] = []
    @IBOutlet weak var tableView: UITableView!
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavigationBar()

        tableView.delegate = self
        tableView.dataSource = self

        print("📲 ReminderVC loaded")

        bindViewModel()

        viewModel?.loadAllTasksForReminder() // ✅ correct source
    }
    
    private func setupNavigationBar() {
        let profileLabel = UILabel()
        profileLabel.text = "Reminders"
        profileLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        profileLabel.textColor = .label
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: profileLabel)
    }
    private func bindViewModel() {

        viewModel?.onReminderTasksUpdated = { [weak self] tasks in
            guard let self = self else { return }

            print("🔔 ReminderVC received data")

            self.reminderTasks = tasks

            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        }
    }
    private func formatDueDate(_ dateString: String) -> String {

        let fixedString = dateString.replacingOccurrences(of: "z", with: "Z")

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSZ"

        guard let date = formatter.date(from: fixedString) else {
            print("❌ Due date parse failed: \(dateString)")
            return "Invalid date"
        }

        let output = DateFormatter()
        output.dateFormat = "MMM d - hh:mm a"

        return output.string(from: date)
    }
    private func formatReminder(_ remindOn: String?) -> String {

        guard let remindOn = remindOn, !remindOn.isEmpty else {
            return "No Reminder Set"
        }

        let fixedString = remindOn.replacingOccurrences(of: "z", with: "Z")

        var date: Date?

        // Try FULL datetime format first
        let fullFormatter = DateFormatter()
        fullFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSZ"
        date = fullFormatter.date(from: fixedString)

        // If failed, try DATE ONLY format
        if date == nil {
            let dateOnlyFormatter = DateFormatter()
            dateOnlyFormatter.dateFormat = "yyyy-MM-dd"
            date = dateOnlyFormatter.date(from: fixedString)
        }

        guard let finalDate = date else {
            print("❌ Reminder parse failed completely: \(remindOn)")
            return "Reminder Set"
        }

        let calendar = Calendar.current

        // If NO TIME (date-only case), show simple format
        if !fixedString.contains("T") {
            let df = DateFormatter()
            df.dateFormat = "MMM d"
            return "Reminder: \(df.string(from: finalDate))"
        }

        // If HAS TIME → normal logic
        let time = timeString(from: finalDate)

        if calendar.isDateInToday(finalDate) {
            return "Reminder: Today at \(time)"
        } else if calendar.isDateInTomorrow(finalDate) {
            return "Reminder: Tomorrow at \(time)"
        } else {
            let df = DateFormatter()
            df.dateFormat = "MMM d"
            return "Reminder: \(df.string(from: finalDate)) at \(time)"
        }
    }
    private func timeString(from date: Date) -> String {
        let tf = DateFormatter()
        tf.dateFormat = "hh:mm a"
        return tf.string(from: date)
    }
}
extension ReminderViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        print("📊 ReminderVC rows = \(reminderTasks.count)")
        return reminderTasks.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ReminderCell", for: indexPath) as? ReminderTableViewCell else {
            return UITableViewCell()
        }

        let task = reminderTasks[indexPath.row]

        print("🧾 Configuring cell for task: \(task.title)")

        cell.titleLabel.text = task.title.capitalized
        cell.reminderLabel.text = formatReminder(task.remindOn)
        cell.dueOnLabel.text = formatDueDate(task.dueOn)

        return cell
    }
}
