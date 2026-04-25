//
//  CategoryViewController.swift
//  TaskTracker
//
//  Created by Ground 4 on 02/03/26.
//

import UIKit

class CategoryViewController: BaseViewController, UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet weak var tableView: UITableView!
    
    private let viewModel = CategoryViewModel()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        let titleLabel = UILabel()
            titleLabel.text = "Categories"
            titleLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
            titleLabel.textColor = .label
            
            navigationItem.leftBarButtonItem = UIBarButtonItem(customView: titleLabel)
        view.backgroundColor = .systemBackground
        
        tableView.delegate = self
        tableView.dataSource = self
        
        setupBindings()
        
        // Load both — CoreData for add/edit/delete, API for display
        viewModel.loadAPICategories()
        
        viewModel.onAPIcategoriesLoaded = { [weak self] in
              self?.tableView.reloadData()
          }
        
        
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleCategoryCreated),
            name: NSNotification.Name("CategoryCreated"),
            object: nil
        )
        
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        viewModel.loadAPICategories()
    }
    
    // MARK: - Bindings
    private func setupBindings() {
        viewModel.onAPIcategoriesLoaded = { [weak self] in
            self?.tableView.reloadData()
            self?.updateEmptyState()
            print("✅ Table reloaded with API categories")
        }
        viewModel.onError = { message in
            DispatchQueue.main.async { [weak self] in
                self?.showToast(message)
            }
        }
    }
    
    @objc private func handleCategoryCreated() {
        viewModel.loadAPICategories()
        tableView.reloadData()
        updateEmptyState()
        print("✅ CategoryViewController reloaded")
    }
    
    // MARK: - Table
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.apiCategories.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: "CategoryCell",
            for: indexPath
        ) as! CategoryCell
        
        let category = viewModel.apiCategories[indexPath.row]
        cell.categoryNameLabel.text = category.name
        cell.taskCountLabel.text = category.taskCount == 1 ? (String(category.taskCount) + " task") : (String(category.taskCount) + " tasks")
        cell.colorCircleView.backgroundColor = UIColor(hex: category.color)
        cell.colorCircleShadowView.backgroundColor = UIColor(hex: category.color)?.withAlphaComponent(0.2)
        let row = indexPath.row
        let item = viewModel.apiCategories[indexPath.row]
        
        cell.onEditTapped = { [weak self] in
            self?.editCategory(at: row)
        }
        cell.onDeleteTapped = { [weak self] in
            self?.deleteCategory(at: row)
        }
        
        return cell
    }
    
    // MARK: - Add Category
    @IBAction func addCategoryTapped(_ sender: Any) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let addVC = storyboard.instantiateViewController(
            withIdentifier: "AddCategoryViewController"
        ) as? AddCategoryViewController else { return }
        
        addVC.modalPresentationStyle = .overFullScreen
        
        // DO NOT set onAddCategory — that signals edit mode
        addVC.onCategoryCreated = { [weak self] in
            self?.viewModel.loadAPICategories()
        }
        
        present(addVC, animated: false)
    }
    
    // MARK: - Delete
    // MARK: - Delete
    func deleteCategory(at index: Int) {
        let category = viewModel.apiCategories[index]
        viewModel.deleteCategory(categoryId: category.categoryid)
    }

    
    // MARK: - Edit
    func editCategory(at index: Int) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let addVC = storyboard.instantiateViewController(
            withIdentifier: "AddCategoryViewController"
        ) as? AddCategoryViewController else { return }
        
        addVC.modalPresentationStyle = .overFullScreen
        
        // Get category from API list
        let category = viewModel.apiCategories[index]
        addVC.initialCategoryName = category.name
        addVC.initialColorHex = category.color
        
        addVC.onAddCategory = { [weak self] name, colorHex in
            guard let self = self else { return }
            
            self.viewModel.updateCategoryAPI(
                categoryId: category.categoryid,
                name: name,
                colorHex: colorHex
            ) { success, message in
                if success {
                    self.tableView.reloadData()
                    self.updateEmptyState()
                    addVC.animateDismiss()
                    print("✅ Category updated successfully")
                } else {
                    addVC.categoryTextField.shake()
                    print(message)
                    addVC.showError("This category already exists")
                }
            }
        }
        present(addVC, animated: true)
    }
    
    // MARK: - Theme
    @IBAction func themeButtonTapped(_ sender: Any) {}
    
    // MARK: - Empty State
    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "📂\n\nNo Categories Yet\n\nTap + to create your first category"
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 18)
        label.textColor = .secondaryLabel
        return label
    }()
    
    func updateEmptyState() {
        if viewModel.apiCategories.isEmpty {
            tableView.backgroundView = emptyStateLabel
        } else {
            tableView.backgroundView = nil
        }
    }
}
extension CategoryViewController {
    func showToast(_ message: String) {
        let alert = UIAlertController(
            title: "Alert",
            message: message,
            preferredStyle: .alert
        )
        
        let okAction = UIAlertAction(title: "OK", style: .default, handler: nil)
        alert.addAction(okAction)
        
        // Present alert
        if let topVC = UIApplication.shared
            .connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
            .first?.rootViewController {
            
            var currentVC = topVC
            while let presented = currentVC.presentedViewController {
                currentVC = presented
            }
            
            currentVC.present(alert, animated: true)
        }
    }
}
