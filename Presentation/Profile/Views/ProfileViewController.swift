//
//  ProfileViewController.swift
//  TaskTracker
//
//  Created by Ground 4 on 02/03/26.
////
//  ProfileViewController.swift
//  TaskTracker
//

import UIKit

class ProfileViewController: BaseViewController {
    let viewModel = ProfileViewModel()
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var profileCardContainer: UIView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var profileImageView: UIImageView!
    
    // MARK: - Data
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupProfileImageTap()
        setupNavigationBar()
        setupProfileCard()
        setupTableView()
        setupProfileCardTap() // ✅ ADD THIS
        loadUserData()
        viewModel.fetchLogs(isInitial: true)
        bindViewModel()
    }

    private func setupProfileCardTap() {
        profileCardContainer.isUserInteractionEnabled = true
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(profileCardTapped))
        tapGesture.delegate = self // ✅ IMPORTANT (prevents conflict)
        
        profileCardContainer.addGestureRecognizer(tapGesture)
    }

    @objc private func profileCardTapped() {
        let storyboard = UIStoryboard(name: "ProfileDetail", bundle: nil) // change if different
        let vc = storyboard.instantiateViewController(withIdentifier: "UpdateUserDetailViewController") as! UpdateUserDetailViewController
        navigationController?.pushViewController(vc, animated: true)
        vc.onProfileUpdated = { [weak self] in
            self?.reloadProfileData()
        }
    }
    private func reloadProfileData() {
        loadUserData()
        viewModel.fetchLogs(isInitial: true)
    }
    
    private func bindViewModel() {
        
        viewModel.onImageUpdated = { [weak self] image in
            self?.profileImageView.image = image ?? UIImage(named: "default_profile")
        }
        
        viewModel.onLogsUpdated = { [weak self] in
            self?.tableView.reloadData()
        }
        
        viewModel.onError = { error in
            print("❌ Error:", error)
        }
    }
    
    // When navigating
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if let vc = segue.destination as? ProfileDetailViewController {
            vc.viewModel = self.viewModel
            vc.viewModel.onImageUpdated = { [weak self] image in
                print("✅ UI updating")
                if let image = image {
                    self?.profileImageView.image = image
                } else {
                    print("⚠️ Setting default image")
                    self?.profileImageView.image = UIImage(named: "person.crop.circle.fill")
                }
            }
        }
    }
    
    // MARK: - Load Logs
    private func setupProfileImageTap() {
        profileImageView.isUserInteractionEnabled = true // must enable
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(profileImageTapped))
        profileImageView.addGestureRecognizer(tapGesture)
    }

    @objc private func profileImageTapped() {
        let storyboard = UIStoryboard(name: "ProfileDetail", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "ProfileDetailViewController") as! ProfileDetailViewController
        vc.viewModel = self.viewModel 
        navigationController?.pushViewController(vc, animated: true)
    }
    

    
    // MARK: - Setup UI
    private func setupNavigationBar() {
        let profileLabel = UILabel()
        profileLabel.text = "Profile"
        profileLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        profileLabel.textColor = .label
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: profileLabel)
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Logout",
            style: .plain,
            target: self,
            action: #selector(logoutTapped)
        )
    }
    
    private func setupProfileCard() {
        profileCardContainer.backgroundColor = .white
        profileCardContainer.layer.cornerRadius = 16
        profileCardContainer.layer.borderWidth = 0.5
        profileCardContainer.layer.borderColor = UIColor(hex: "#f4f3f6")?.cgColor
        profileCardContainer.layer.shadowColor = UIColor.black.cgColor
        profileCardContainer.layer.shadowOpacity = 0.05
        profileCardContainer.layer.shadowOffset = CGSize(width: 0, height: 2)
        profileCardContainer.layer.shadowRadius = 6
        profileCardContainer.layer.masksToBounds = false
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 80
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 16, right: 0)
        if #available(iOS 15.0, *) {
            tableView.sectionHeaderTopPadding = 0
        }
    }
    
    // MARK: - Actions
    @objc func logoutTapped() {
        if let cookies = HTTPCookieStorage.shared.cookies {
            cookies.forEach { HTTPCookieStorage.shared.deleteCookie($0) }
        }
        KeychainHelper.shared.deleteToken()
        if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
            sceneDelegate.switchToAuth()
        }
    }
}

// MARK: - TableView
extension ProfileViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.activities.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "ActivityCell",
            for: indexPath
        ) as! ActivityCell
        
        let activity = viewModel.activities[indexPath.row]
        cell.configure(with: activity)
        
        return cell
    }
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.frame.size.height
        
        // When user reaches bottom
        if offsetY > contentHeight - height - 100 {
            viewModel.fetchLogs()
        }
    }
}

// MARK: - Header + User Data
extension ProfileViewController {
    
    private func loadUserData() {
        let user = viewModel.getUserData()
        nameLabel.text = user.name
        emailLabel.text = user.email    }
}
extension ProfileViewController: UIGestureRecognizerDelegate {
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        
        // If tap is inside profileImageView → ignore container tap
        if touch.view?.isDescendant(of: profileImageView) == true {
            return false
        }
        
        return true
    }
}
