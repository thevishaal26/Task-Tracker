//
//  CategoryCell.swift
//  TaskTracker
//
//  Created by Ground 4 on 09/03/26.
//

import UIKit

class CategoryCell: UITableViewCell {

    
    @IBOutlet weak var categoryNameLabel: UILabel!
    
    @IBOutlet weak var taskCountLabel: UILabel!
    
    @IBOutlet weak var colorCircleView: UIView!
    
    @IBOutlet weak var colorCircleShadowView: UIView!
    @IBOutlet weak var editButton: UIButton!
    
    @IBOutlet weak var deleteButton: UIButton!
    // Closures
    var onEditTapped: (() -> Void)?
    var onDeleteTapped: (()-> Void)?
    
    // actions of edit and delete buttons
    @IBAction func editButtonTapped(_ sender: Any) {
        onEditTapped?()
    }
    @IBAction func deleteButtonTapped(_ sender: Any) {
        onDeleteTapped?()
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
