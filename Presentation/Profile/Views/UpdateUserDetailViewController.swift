//
//  UpdateUserDetailViewController.swift
//  TaskTracker
//
//  Created by Ground 4 on 09/04/26.
//

import UIKit
import UIKit

class UpdateUserDetailViewController: BaseViewController {

    // MARK: - Outlets
    private let viewModel = ProfileViewModel()
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var oldPasswordTextField: UITextField!
    @IBOutlet weak var newPasswordTextField: UITextField!
    @IBOutlet weak var confirmPasswordTextField: UITextField!

    @IBOutlet weak var updateButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    var onProfileUpdated: (() -> Void)?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
    }

    // MARK: - Setup
    private func bindViewModel() {
        viewModel.onUpdateSuccess = { [weak self] data in
            self?.showLoading(false)
            self?.showSuccessAlert()
            self?.nameTextField.text = data.name
            // Save updated name to UserDefaults
            UserDefaults.standard.set(data.name, forKey: "user_name")
            print("✅ User updated — name: \(data.name), email: \(data.email)")
            self?.onProfileUpdated?() 
        }
        viewModel.onError = { [weak self] error in
            self?.showLoading(false)
            self?.showAlert(message: error)
            print("❌ Update error: \(error)")
        }
    }
    private func setupUI() {
        activityIndicator.isHidden = true
        updateButton.layer.cornerRadius = 10

        [nameTextField,
         oldPasswordTextField,
         newPasswordTextField,
         confirmPasswordTextField].forEach {
            $0?.delegate = self
        }
    }

    // MARK: - Button Action

    @IBAction func updateButtonTapped(_ sender: UIButton) {

        let name = nameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        let oldPassword = oldPasswordTextField.text
        let newPassword = newPasswordTextField.text
        let confirmPassword = confirmPasswordTextField.text

        if !isValidInput(name: name,
                         oldPassword: oldPassword,
                         newPassword: newPassword,
                         confirmPassword: confirmPassword) {
            return
        }

        var params: [String: Any] = [:]

        if let name = name, !name.isEmpty {
            params["name"] = name
        }

        if let old = oldPassword, !old.isEmpty,
           let new = newPassword, !new.isEmpty {
            params["oldPassword"] = old   // ← was "old_password"
            params["newPassword"] = new   // ← was "new_password"
        }

        callUpdateAPI(params: params)
    }

    // MARK: - Validation

    private func isValidInput(name: String?,
                              oldPassword: String?,
                              newPassword: String?,
                              confirmPassword: String?) -> Bool {

        let isNameFilled = !(name?.isEmpty ?? true)
        let isPasswordFlowStarted = !(oldPassword?.isEmpty ?? true) ||
                                   !(newPassword?.isEmpty ?? true) ||
                                   !(confirmPassword?.isEmpty ?? true)

        if !isNameFilled && !isPasswordFlowStarted {
            showAlert(message: "Please enter name or password to update.")
            return false
        }

        if isPasswordFlowStarted {

            if oldPassword?.isEmpty ?? true {
                showAlert(message: "Please enter old password.")
                return false
            }

            if newPassword?.isEmpty ?? true {
                showAlert(message: "Please enter new password.")
                return false
            }

            if confirmPassword?.isEmpty ?? true {
                showAlert(message: "Please confirm your password.")
                return false
            }

            if newPassword != confirmPassword {
                showAlert(message: "New password and confirm password do not match.")
                return false
            }

            if let newPassword = newPassword, newPassword.count < 6 {
                showAlert(message: "Password must be at least 6 characters.")
                return false
            }
        }

        return true
    }

    // MARK: - API Call (Dummy)

    private func callUpdateAPI(params: [String: Any]) {
        showLoading(true)  // show while API runs

        let name = params["name"] as? String
        let oldPassword = params["oldPassword"] as? String
        let newPassword = params["newPassword"] as? String

        viewModel.updateUser(
            name: name,
            oldPassword: oldPassword,
            newPassword: newPassword
        )
        // ❌ DO NOT call showLoading(false) here — ViewModel calls it via callback
    }

    // MARK: - UI Helpers

    private func showLoading(_ show: Bool) {
        activityIndicator.isHidden = !show
        show ? activityIndicator.startAnimating() : activityIndicator.stopAnimating()
        updateButton.isEnabled = !show
    }

    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error",
                                      message: message,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func showSuccessAlert() {
        let alert = UIAlertController(title: "Success",
                                      message: "Details updated successfully.",
                                      preferredStyle: .alert)

        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
            self.navigationController?.popViewController(animated: true)
        }))

        present(alert, animated: true)
    }
}

// MARK: - UITextFieldDelegate

extension UpdateUserDetailViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {

        switch textField {
        case nameTextField:
            oldPasswordTextField.becomeFirstResponder()

        case oldPasswordTextField:
            newPasswordTextField.becomeFirstResponder()

        case newPasswordTextField:
            confirmPasswordTextField.becomeFirstResponder()

        case confirmPasswordTextField:
            textField.resignFirstResponder()

        default:
            textField.resignFirstResponder()
        }

        return true
    }
}
