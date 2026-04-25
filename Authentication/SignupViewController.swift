//
//  SignupViewController.swift
//  TaskTracker
//
//  Created by Ground 4 on 18/02/26.
//
import UIKit

class SignupViewController: UIViewController {
    
    private let viewModel = SignupViewModel()
    
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var confirmPasswordTextField: UITextField!
    @IBOutlet weak var signupButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        nameTextField.layer.borderColor = UIColor(hex: "dadadb")?.cgColor
        emailTextField.layer.borderColor = UIColor(hex: "dadadb")?.cgColor
        passwordTextField.layer.borderColor = UIColor(hex: "dadadb")?.cgColor
        confirmPasswordTextField.layer.borderColor = UIColor(hex: "dadadb")?.cgColor
        
        setupPasswordToggle()
        setupBindings()
        setupTextFieldTargets()
        
        signupButton.isEnabled = false
        signupButton.alpha = 0.5
    }
    
    // MARK: - IBAction
    @IBAction func goToLoginButtonTapped(_ sender: Any) {
        goToSignin()
    }
    
    @IBAction func textFieldDidChange(_ sender: UITextField) {
        validateForm()
    }
    
    @IBAction func signUpButtonTapped(_ sender: Any) {
        
        // safety check (prevents edge cases)
        guard isFormValid() else {
            showAlert(message: "Please fill all fields correctly")
            return
        }
        
        let name = nameTextField.text!.trimmingCharacters(in: .whitespacesAndNewlines)
        let email = emailTextField.text!.trimmingCharacters(in: .whitespacesAndNewlines)
        let password = passwordTextField.text!
        
        viewModel.signup(name: name, email: email, password: password)
    }
    
    // MARK: - Validation
    private func validateForm() {
        let isValid = isFormValid()
        
        signupButton.isEnabled = isValid
        signupButton.alpha = isValid ? 1.0 : 0.5
    }
    
    private func isFormValid() -> Bool {
        let name = nameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let email = emailTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = passwordTextField.text ?? ""
        let confirm = confirmPasswordTextField.text ?? ""
        
        return
            !name.isEmpty &&
            email.isValidEmail() &&
            password.count >= 6 &&
            password == confirm
    }
    
    // MARK: - ViewModel Binding
    private func setupBindings() {
        
        viewModel.onSuccess = { [weak self] in
            self?.goToHome()
        }
        
        viewModel.onError = { [weak self] message in
            self?.showAlert(message: message)
        }
        
        viewModel.isLoading = { isLoading in
            print("Loading: \(isLoading)")
        }
    }
    
    // MARK: - TextField Targets
    private func setupTextFieldTargets() {
        [nameTextField,
         emailTextField,
         passwordTextField,
         confirmPasswordTextField].forEach {
            $0?.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        }
    }
    
    // MARK: - Navigation
    func goToHome() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let tabBar = storyboard.instantiateViewController(withIdentifier: "MainTabBarController")
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let sceneDelegate = windowScene.delegate as? SceneDelegate {
            
            sceneDelegate.window?.rootViewController = tabBar
            sceneDelegate.window?.makeKeyAndVisible()
        }
    }
    
    func goToSignin() {
        navigationController?.popViewController(animated: true)
    }
    
    // MARK: - Alerts
    func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    // MARK: - Password Toggle
    private func setupPasswordToggle() {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "eye"), for: .normal)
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
}
