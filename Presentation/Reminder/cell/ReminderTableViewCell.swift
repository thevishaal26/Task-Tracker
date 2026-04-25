//
//  ReminderTableViewCell.swift
//  TaskTracker
//
//  Created by Ground 4 on 08/04/26.
//

import UIKit

class ReminderTableViewCell: UITableViewCell {

    @IBOutlet weak var cardView: UIView!
    
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var dueOnLabel: UILabel!
    @IBOutlet weak var reminderLabel: UILabel!
    override func layoutSubviews() {
        super.layoutSubviews()
        
        cardView.layer.shadowPath = UIBezierPath(
            roundedRect: cardView.bounds,
            cornerRadius: 12
        ).cgPath
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        print("tableviewcell loaded i am ReminderTableViewCell")
        setupCard()
    }

    private func setupCard() {
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.05
        cardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardView.layer.shadowRadius = 4
        
        cardView.layer.masksToBounds = false
    }



}
