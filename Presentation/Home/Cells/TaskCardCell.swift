//
//  TaskCardCell.swift
//  TaskTracker
//

import UIKit

class TaskCardCell: UITableViewCell {

    static let identifier = "TaskCardCell"

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = 16
        view.layer.borderWidth = 0.5
        view.layer.borderColor = UIColor.systemGray5.cgColor
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .label
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let timeIcon: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "clock")
        iv.tintColor = .tertiaryLabel
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let timeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13, weight: .regular)
        label.textColor = .tertiaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let categoryDot: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 5
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let categoryLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        label.layer.cornerRadius = 12
        label.clipsToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let statusBadge: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textAlignment = .center
        label.layer.cornerRadius = 12
        label.layer.borderWidth = 1
        label.clipsToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear

        contentView.addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(timeIcon)
        containerView.addSubview(timeLabel)
        containerView.addSubview(categoryDot)
        containerView.addSubview(categoryLabel)
        containerView.addSubview(statusBadge)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            // Title — full width minus time area
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -100),

            // Time label — top right
            timeLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 18),
            timeLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),

            // Time icon — left of time label
            timeIcon.centerYAnchor.constraint(equalTo: timeLabel.centerYAnchor),
            timeIcon.trailingAnchor.constraint(equalTo: timeLabel.leadingAnchor, constant: -4),
            timeIcon.widthAnchor.constraint(equalToConstant: 13),
            timeIcon.heightAnchor.constraint(equalToConstant: 13),

            // Category dot
            categoryDot.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 22),
            categoryDot.centerYAnchor.constraint(equalTo: categoryLabel.centerYAnchor),
            categoryDot.widthAnchor.constraint(equalToConstant: 10),
            categoryDot.heightAnchor.constraint(equalToConstant: 10),

            // Category label
            categoryLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            categoryLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            categoryLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),
            categoryLabel.heightAnchor.constraint(equalToConstant: 28),

            // Status badge — right after category
            statusBadge.centerYAnchor.constraint(equalTo: categoryLabel.centerYAnchor),
            statusBadge.leadingAnchor.constraint(equalTo: categoryLabel.trailingAnchor, constant: 8),
            statusBadge.heightAnchor.constraint(equalToConstant: 28),
            statusBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 72)
        ])
    }

    func configure(title: String, time: String, category: String, status: String, categoryColor: UIColor) {
        let isOverdue = status.lowercased() == "overdue"
        let isCompleted = status.lowercased() == "completed"

        // Card background — red tint for overdue
        containerView.backgroundColor = isOverdue
            ? UIColor.systemRed.withAlphaComponent(0.06)
            : .systemBackground
        containerView.layer.borderColor = isOverdue
            ? UIColor.systemRed.withAlphaComponent(0.3).cgColor
            : UIColor.systemGray5.cgColor

        // Time
        timeLabel.text = time.isEmpty ? "" : time
        timeLabel.textColor = isOverdue ? .systemRed : .tertiaryLabel
        timeIcon.tintColor  = isOverdue ? .systemRed : .tertiaryLabel

        // Category pill — dot inside pill
        let catColor = categoryColor
        categoryDot.backgroundColor = catColor
        categoryLabel.text = "      \(category)  "
        categoryLabel.textColor = catColor
        categoryLabel.backgroundColor = catColor.withAlphaComponent(0.12)

        // Status badge
        let (statusText, statusColor) = statusAppearance(for: status)
        statusBadge.text = "  \(statusText)  "
        statusBadge.textColor = statusColor
        statusBadge.backgroundColor = statusColor.withAlphaComponent(0.12)
        statusBadge.layer.borderColor = statusColor.cgColor

        // Title
        if isCompleted {
            titleLabel.attributedText = NSAttributedString(
                string: title,
                attributes: [
                    .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                    .foregroundColor: UIColor.tertiaryLabel
                ]
            )
        } else {
            titleLabel.attributedText = nil
            titleLabel.text = title
            titleLabel.textColor = .label
        }
        containerView.alpha = 1.0
    }

    private func statusAppearance(for status: String) -> (String, UIColor) {
        switch status.lowercased() {
        case "pending":   return ("Pending",   .systemRed)
        case "ongoing":   return ("Ongoing",   .systemBlue)
        case "completed": return ("Completed", .systemGreen)
        default:          return (status,      .secondaryLabel)
        }
    }

    private func categoryColor(for category: String) -> UIColor {
        let colors: [UIColor] = [
            .systemBlue, .systemPurple, .systemGreen,
            .systemOrange, .systemTeal, .systemIndigo,
            .systemPink, .systemRed, .systemYellow
        ]
        switch category.lowercased() {
        case "work":     return .systemBlue
        case "personal": return .systemPurple
        case "shopping": return .systemOrange
        case "health":   return .systemRed
        case "study":    return .systemIndigo
        case "learning": return .systemPurple
        default:
            let index = abs(category.hashValue) % colors.count
            return colors[index]
        }
    }
}
