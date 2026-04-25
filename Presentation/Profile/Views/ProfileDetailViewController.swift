//
//  ProfileDetailViewController.swift
//  TaskTracker
//
//  Created by Ground 4 on 08/04/26.
//

import UIKit

class ProfileDetailViewController: BaseViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    var viewModel: ProfileViewModel!
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        // Do any additional setup after loading the view.
    }
    
    private func setupNavigationBar() {
        // Create label
        let profileLabel = UILabel()
        profileLabel.text = "Profile"
        profileLabel.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        profileLabel.textColor = .label

        // Put label inside a container (important for spacing)
        let container = UIStackView(arrangedSubviews: [profileLabel])
        container.axis = .horizontal
        container.alignment = .center
        container.spacing = 4

        // Assign to left side
        navigationItem.leftItemsSupplementBackButton = true
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: container)
    }
    
    @IBAction func uploadImageButtonTapped(_ sender: Any) {
        print("i am upload image button in profile detail vc")
        showImagePicker()
    }
    
    @IBAction func removeImageButtonTapped(_ sender: Any) {
        print("i am remove image button in profile detail vc")
        print("👉 Calling viewModel:", viewModel as Any)
        viewModel.removeImage()
    }
    
    @IBAction func downloadImageButtonTapped(_ sender: Any) {
        print("i am download image button in profile detail vc")
        print("👉 Calling viewModel:", viewModel as Any)
        viewModel.downloadImage()
    }

}
// MARK: - Image Picker
extension ProfileDetailViewController {
    
    private func showImagePicker() {
        let alert = UIAlertController(title: "Select Image", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Camera", style: .default) { [weak self] _ in
            guard let self = self else { return }
            
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                self.openPicker(source: .camera)
            } else {
                self.showAlert("Camera not available on simulator")
            }
        })
        
        alert.addAction(UIAlertAction(title: "Gallery", style: .default) { [weak self] _ in
            self?.openPicker(source: .photoLibrary)
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func openPicker(source: UIImagePickerController.SourceType) {
        guard UIImagePickerController.isSourceTypeAvailable(source) else { return }
        
        let picker = UIImagePickerController()
        picker.sourceType = source
        picker.delegate = self
        present(picker, animated: true)
    }
    
    func imagePickerController(_ picker: UIImagePickerController,
                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        print("✅ Image selected")
        picker.dismiss(animated: true)
        
        if let image = info[.originalImage] as? UIImage {
            print("✅ Image passed to ViewModel")
            viewModel.uploadImage(image)
        }
    }
    private func showAlert(_ message: String, title: String = "Alert") {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        
        present(alert, animated: true)
    }
}

