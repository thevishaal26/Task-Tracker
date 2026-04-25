//
//  SplashViewController.swift
//  TaskTracker
//
//  Created by Ground 4 on 20/02/26.
//

import UIKit

class SplashViewController: UIViewController {

    
    
    /// all outlets and actions are kept below
    @IBOutlet weak var logoImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var progressView: UIProgressView!

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        setupUI()
        startLoading()
    }
    // setupUI function
    private func setupUI(){
        logoImageView.layer.cornerRadius = logoImageView.frame.width / 2
        logoImageView.clipsToBounds = true
        progressView.progress = 0.0
    }
    
    // startLoading function
    private func startLoading(){
        var progress: Float = 0.0
        
        Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) {timer in
            progress += 0.02
            self.progressView.setProgress(progress, animated: true)
            
            if progress >= 1.0{
                timer.invalidate()
                self.moveToNextScreen()
            }
        }
    }
    
    // moveToNextScreen function
    private func moveToNextScreen() {
        let hasSeenOnboarding = UserDefaults.standard.bool(forKey: "hasSeenOnboarding")
        
        if !hasSeenOnboarding {
            // First time — show onboarding
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let onboardingVC = storyboard.instantiateViewController(
                withIdentifier: "OnboardingViewController"
            )
            view.window?.rootViewController = onboardingVC
            
        } else if let cookies = HTTPCookieStorage.shared.cookies,
                  cookies.contains(where: { $0.name == "connect.sid" }) {
            // Already logged in — go to main app
            if let sceneDelegate = view.window?.windowScene?.delegate as? SceneDelegate {
                sceneDelegate.switchToMainApp()
            }
            
        } else {
            // Not logged in — go to login
            let storyboard = UIStoryboard(name: "Auth", bundle: nil)
            let loginVC = storyboard.instantiateViewController(
                withIdentifier: "LoginViewController"
            )
            let nav = UINavigationController(rootViewController: loginVC)
            view.window?.rootViewController = nav
        }
        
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
