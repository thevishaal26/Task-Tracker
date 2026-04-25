//
//  ForgotPasswordViewController.swift
//  TaskTracker
//
//  Created by Ground 4 on 01/04/26.
//

import UIKit

class ForgotPasswordViewController: UIViewController {

    @IBOutlet weak var emailTextField: UITextField!
    
    private let viewModel = ForgotPasswordViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBindings()
        emailTextField.layer.borderColor = UIColor(hex: "dadadb")?.cgColor
    }
    
    private func setupBindings() {
        viewModel.onSuccess = { [weak self] _ in
            self?.showAlert(
                title: "Email Sent",
                message: "Check your inbox for the password reset link."
            )
        }
        viewModel.onFailure = { [weak self] message in
            self?.showAlert(title: "Error", message: message)
        }
        viewModel.onLoadingChanged = { [weak self] isLoading in
            self?.view.isUserInteractionEnabled = !isLoading
        }
    }
    
    @IBAction func forgotPasswordButtonTapped(_ sender: Any) {
        let email = emailTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        viewModel.forgotPassword(email: email)
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
