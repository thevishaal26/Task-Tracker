//
//  MainTabBarController.swift
//  TaskTracker
//
//  Created by Ground 4 on 02/03/26.
//

import UIKit

class MainTabBarController: UITabBarController {
    private let sharedViewModel = HomeViewModel()
    override func viewDidLoad() {
        super.viewDidLoad()
        tabBar.tintColor = .systemBlue
        tabBar.unselectedItemTintColor = .gray
        setupTabs()
    }
    

    private func setupTabs() {

        let storyboard = UIStoryboard(name: "Main", bundle: nil)

        let homeVC = storyboard.instantiateViewController(
            withIdentifier: "HomeViewController"
        ) as! HomeViewController
        homeVC.viewModel = sharedViewModel
        homeVC.tabBarItem = UITabBarItem(
            title: "Home",
            image: UIImage(systemName: "house"),
            tag: 0
        )

        let categoryVC = storyboard.instantiateViewController(
            withIdentifier: "CategoryViewController"
        ) as! CategoryViewController
        
        categoryVC.tabBarItem = UITabBarItem(
            title: "Category",
            image: UIImage(systemName: "square.grid.2x2"),
            tag: 1
        )

        let logsVC = storyboard.instantiateViewController(withIdentifier: "ReminderViewController") as! ReminderViewController
        logsVC.tabBarItem = UITabBarItem(
            title: "Reminder",
            image: UIImage(systemName: "clock"),
            tag: 2
        )
        logsVC.viewModel = sharedViewModel 
        let profileVC = storyboard.instantiateViewController(withIdentifier: "ProfileViewController") as! ProfileViewController
        
        profileVC.tabBarItem = UITabBarItem(
            title: "Profile",
            image: UIImage(systemName: "person"),
            tag: 3
        )
        
        viewControllers = [
            UINavigationController(rootViewController: homeVC),
            UINavigationController(rootViewController: categoryVC),
            UINavigationController(rootViewController: logsVC),
            UINavigationController(rootViewController: profileVC)
        ]
    }
}
