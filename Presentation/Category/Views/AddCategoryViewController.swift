//
//  AddCategoryViewController.swift
//  TaskTracker
//
//  Created by Ground 4 on 11/03/26.
//
import UIKit

class AddCategoryViewController: BaseViewController {
    
    // viewModel entity
    private let viewModel = AddCategoryViewModel()
    private let categoryViewModel = CategoryViewModel()
    
    // this variable will store the hex string of the currently selected color
    var selectedColorHex: String?
    
    // closure to send back the data
    var onAddCategory: ((String, String) -> Void)?
    
    // variable for storing initial category name
    var initialCategoryName: String?
    
    // variable for storing initial color hex of a category
    var initialColorHex: String?
    // on duplicate category
    var onDuplicateCategory: (() -> Void)?
    var onCategoryCreated: (() -> Void)?
    
    
    // MARK: - Outlets
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var categoryTextField: UITextField!
    @IBOutlet weak var addCategoryButton: UIButton!
    //error label outlet
    
    @IBOutlet weak var errorLabel: UILabel!
    
    /// color picker buttons
    @IBOutlet weak var blueColorButton: UIButton!
    @IBOutlet weak var greenColorButton: UIButton!
    @IBOutlet weak var redColorButton: UIButton!
    @IBOutlet weak var yellowColorButton: UIButton!
    @IBOutlet weak var purpleColorButton: UIButton!
    @IBOutlet weak var pinkColorButton: UIButton!
    @IBOutlet weak var tealColorButton: UIButton!
    @IBOutlet weak var orangeColorButton: UIButton!
    @IBOutlet weak var dimmedBackgroundView: UIView!
    @IBOutlet weak var alertContainerView: UIView!
    
    
    // MARK: - Actions
    
    @IBAction func closeButtonTapped(_ sender: Any) {
        animateDismiss()
    }
    
    
    @IBAction func addCategoryTapped(_ sender: Any) {
        guard let text = categoryTextField.text, !text.isEmpty else { return }
        
        let categoryName = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let result = categoryViewModel.validateCategory(
            name: categoryName,
            colorHex: selectedColorHex
        )
        
        switch result {
        case .success(let name, let color):
            
            // EDIT MODE — parent set onAddCategory → let parent handle API
            if let onAddCategory = onAddCategory {
                onAddCategory(name, color)
                return
            }
            
            // ADD MODE — call API directly
            categoryViewModel.addCategoryFromAPI(
                name: name,
                colorHex: color
            ) { [weak self] success, message in
                guard let self = self else { return }
                if success {
                    print("✅ Category created in backend")
                    self.onCategoryCreated?()
                    self.animateDismiss()
                } else {
                    self.categoryTextField.shake()
                    self.showError(message ?? "Failed to create category")
                }
            }
            
        case .emptyName:
            categoryTextField.shake()
        }
    }
    
    
    @IBAction func colorButtonTapped(_ sender: UIButton) {
        
        print("color button is tapped")
        
        let colorButtons = [
            blueColorButton,
            greenColorButton,
            redColorButton,
            yellowColorButton,
            purpleColorButton,
            pinkColorButton,
            tealColorButton,
            orangeColorButton
        ]
        
        // remove border from all buttons
        colorButtons.forEach { btn in
            btn?.layer.borderWidth = 0
        }
        
        // Highlight selected button
        sender.layer.borderWidth = 2
        sender.layer.borderColor = UIColor.label.cgColor
        
        // store selected color
        switch sender {
        case blueColorButton:
            selectedColorHex = "#0A84FF"
        case greenColorButton:
            selectedColorHex = "#34C759"
        case redColorButton:
            selectedColorHex = "#FF3B30"
        case yellowColorButton:
            selectedColorHex = "#FFD60A"
        case purpleColorButton:
            selectedColorHex = "#AF52DE"
        case pinkColorButton:
            selectedColorHex = "#FF2D55"
        case tealColorButton:
            selectedColorHex = "#5AC8FA"
        case orangeColorButton:
            selectedColorHex = "#FF9500"
        default:
            selectedColorHex = nil
        }
    }
    
    @IBAction func textFieldEditingChanged(_ sender: Any) {
        errorLabel.isHidden = true
    }
    
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // TextField style
        categoryTextField.layer.borderWidth = 1
        categoryTextField.layer.borderColor = UIColor.separator.cgColor
        categoryTextField.layer.cornerRadius = 10
        
        addLeftPadding(to: categoryTextField)
        
        // Color buttons styling
        let colorButtons = [
            blueColorButton,
            greenColorButton,
            redColorButton,
            yellowColorButton,
            purpleColorButton,
            pinkColorButton,
            tealColorButton,
            orangeColorButton
        ]
        
        colorButtons.forEach { button in
            button?.layer.cornerRadius = 16
            button?.clipsToBounds = true
        }
        
        // Edit Mode
        if let name = initialCategoryName {
            categoryTextField.text = name
            titleLabel.text = "Edit Category"
            addCategoryButton.setTitle("Update Category", for: .normal)
        }
        
        // preselect color
        selectInitialColor()
        //select Default color
        selectDefaultColor()
        // this listens for taps outside the alert card
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        dimmedBackgroundView.addGestureRecognizer(tapGesture)
        alertContainerView.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        alertContainerView.alpha = 0
        dimmedBackgroundView.alpha = 0
        errorLabel.isHidden = true
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        animateAlertIn()
    }
    
    
    // MARK: - Helpers
    
    func addLeftPadding(to textField: UITextField) {
        let paddingView = UIView(
            frame: CGRect(x: 0, y: 0, width: 12, height: textField.frame.height)
        )
        
        textField.leftView = paddingView
        textField.leftViewMode = .always
    }
    
    
    func selectInitialColor() {
        
        guard let hex = initialColorHex else { return }
        
        let mapping: [String: UIButton] = [
            "#0A84FF": blueColorButton,
            "#34C759": greenColorButton,
            "#FF3B30": redColorButton,
            "#FFD60A": yellowColorButton,
            "#AF52DE": purpleColorButton,
            "#FF2D55": pinkColorButton,
            "#5AC8FA": tealColorButton,
            "#FF9500": orangeColorButton
        ]
        
        if let button = mapping[hex] {
            button.layer.borderWidth = 2
            button.layer.borderColor = UIColor.label.cgColor
            selectedColorHex = hex
        }
    }
    func selectDefaultColor() {
        
        blueColorButton.layer.borderWidth = 2
        blueColorButton.layer.borderColor = UIColor.label.cgColor
        selectedColorHex = "#0A84FF"
    }
    @objc func backgroundTapped() {
        animateDismiss()
    }
    func animateAlertIn() {
        UIView.animate(withDuration: 0.25) {

             self.dimmedBackgroundView.alpha = 0.4
             self.alertContainerView.alpha = 1
             self.alertContainerView.transform = .identity
         }
    }
    func animateDismiss() {

        UIView.animate(withDuration: 0.2, animations: {

            self.dimmedBackgroundView.alpha = 0
            self.alertContainerView.alpha = 0
            self.alertContainerView.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)

        }) { _ in
            self.dismiss(animated: false)
        }
    }
    func showError(_ message: String ){
        errorLabel.text = message
        errorLabel.isHidden = false
    }
}

