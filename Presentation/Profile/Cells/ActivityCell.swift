//
//  ActivityCell.swift
//  TaskTracker
//
//  Created by Ground 4 on 07/04/26.
//
import UIKit

class ActivityCell: UITableViewCell {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var cardView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        selectionStyle = .none
        
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        
        // Card UI
        cardView.backgroundColor = .white
        let borderColor = UIColor(hex: "#f4f3f6")?.cgColor
        cardView.layer.borderColor = borderColor
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.06
        cardView.layer.shadowOffset = CGSize(width: 0, height: 3)
        cardView.layer.shadowRadius = 8
        cardView.layer.masksToBounds = false
    }
    
    func configure(with activity: Activity) {
        timeLabel.text = activity.title    // actionType — top label
        titleLabel.text = activity.time  // taskName — bottom label
    }
}
