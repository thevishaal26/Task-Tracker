//
//  OnboardingViewController.swift
//  TaskTracker
//
//  Created by Ground 4 on 26/02/26.
//

import UIKit

class OnboardingViewController: UIViewController {

    
    // all outlets are here
    
    
    @IBOutlet weak var imageView: UIImageView!
    
    
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var subtitleLabel: UILabel!
    
    @IBOutlet weak var pageControl: UIPageControl!
    
    @IBOutlet weak var nextButton: UIButton!
    
    // nextButtonAction
    
    @IBAction func nextButtonTapped(_ sender: Any) {
        
        if viewModel.isLastPage {
            viewModel.finishOnboarding()
            navigateToLogin()
        } else {
            viewModel.goToNextPage()
            bindViewModel()
        }
    }


    
    private let viewModel = OnboardingViewModel()
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // setupUI
        setupUI()
        bindViewModel()
        // Do any additional setup after loading the view.
    }
    
    
    //bindViewModel
    private func bindViewModel() {
        let page = viewModel.currentPageData
        imageView.image = UIImage(named: viewModel.imageName)
        titleLabel.text = page.title
        subtitleLabel.text = page.subtitle
        pageControl.currentPage = viewModel.currentPage
        let buttonTitle = viewModel.isLastPage ? "Get Started" : "Next"
        nextButton.setTitle(buttonTitle, for: .normal)
    }
    
    // setupUI function
    private func setupUI() {
        pageControl.numberOfPages = viewModel.numberOfPages
    }
    
    
    //navigateToLogin
     private func navigateToLogin() {
    let storyboard = UIStoryboard(name: "Auth", bundle: nil)
    let loginVC = storyboard.instantiateViewController(withIdentifier: "LoginViewController")
    let nav = UINavigationController(rootViewController: loginVC)
    
    view.window?.rootViewController = nav
    view.window?.makeKeyAndVisible()
}
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
