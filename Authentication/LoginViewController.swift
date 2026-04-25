//
//  LoginViewController.swift
//  TaskTracker
//
//  Created by Ground 4 on 18/02/26.
//

//
//  LoginViewController.swift
//  TaskTracker
//

import UIKit

class LoginViewController: UIViewController {
    
    // MARK: - Outlets
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var loginButton: UIButton!
    
    // MARK: - ViewModel
    private let viewModel = LoginViewModel()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupPasswordToggle()
        setupBindings()
        loginButton.isEnabled = false
        loginButton.alpha = 0.5
        emailTextField.layer.borderColor = UIColor(hex: "dadadb")?.cgColor
        passwordTextField.layer.borderColor = UIColor(hex: "dadadb")?.cgColor
        emailTextField.addTarget(self, action: #selector(textFieldsChanged), for: .editingChanged)
        passwordTextField.addTarget(self, action: #selector(textFieldsChanged), for: .editingChanged)
    }
    @objc private func textFieldsChanged() {
        print("✏️ Text changed → validating form")
        validateForm()
    }
    
    // MARK: - Bindings
    private func setupBindings() {
        viewModel.onLoginSuccess = { [weak self] in
            guard let self = self else { return }
            if let sceneDelegate = self.view.window?.windowScene?.delegate as? SceneDelegate {
                sceneDelegate.switchToMainApp()
            }
        }
        viewModel.onLoginFailure = { [weak self] message in
            self?.showAlert(message: message)
        }
        viewModel.onLoadingChanged = { [weak self] isLoading in
            self?.loginButton.isEnabled = !isLoading
            self?.loginButton.alpha = isLoading ? 0.5 : 1.0
            self?.loginButton.setTitle(isLoading ? "Logging in..." : "Login", for: .normal)
        }
    }
    
    // MARK: - IBActions
//    @IBAction func textFieldDidChange(_ sender: UITextField) {
//        validateForm()
//    }
    
    @IBAction func loginButtonTapped(_ sender: Any) {
        guard let email = emailTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              let password = passwordTextField.text,
              !email.isEmpty,
              !password.isEmpty else {
            showAlert(message: "Please enter email and password")
            return
        }
        guard email.isValidEmail() else {
            showAlert(message: "Please enter valid email")
            return
        }
        guard password.count >= 6 else {
            showAlert(message: "Password must be at least 6 characters")
            return
        }
        
        // Hand off to ViewModel — ViewController's job ends here
        viewModel.login(email: email, password: password)
    }
    
    @IBAction func signupButtonTapped(_ sender: Any) {
    }
    
    @IBAction func forgotPasswordButtonTapped(_ sender: Any) {
    }
    
    
    @IBAction func goToSignupButtonTapped(_ sender: Any) {
        goToSignup()
    }
    // MARK: - Helpers
    private func validateForm() {
        let email = emailTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        let password = passwordTextField.text ?? ""
        let isValid = email?.isValidEmail() == true && !password.isEmpty && password.count >= 6
        loginButton.isEnabled = isValid
        loginButton.alpha = isValid ? 1.0 : 0.5
    }
    
    private func setupPasswordToggle() {
        let button = UIButton(type: .system)

        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .regular)
        let image = UIImage(systemName: "eye.slash", withConfiguration: config)

        button.setImage(image, for: .normal)
        button.tintColor = .gray

        button.addTarget(self, action: #selector(togglePassword(_:)), for: .touchUpInside)

        passwordTextField.rightView = button
        passwordTextField.rightViewMode = .always
    }
    
    @objc private func togglePassword(_ sender: UIButton) {
        passwordTextField.isSecureTextEntry.toggle()
        let imageName = passwordTextField.isSecureTextEntry ? "eye.slash" : "eye"
        sender.setImage(UIImage(systemName: imageName), for: .normal)
    }
    
    func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    func goToSignup() {
        let storyboard = UIStoryboard(name: "Auth", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "SignupViewController")
        
//        navigationController?.setViewControllers([vc], animated: true)
        navigationController?.pushViewController(vc, animated: true)
    }
}
