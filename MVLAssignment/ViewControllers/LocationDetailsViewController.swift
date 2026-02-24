//
//  LocationDetailsViewController.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 23/02/26.
//

import UIKit

class LocationDetailsViewController: UIViewController {
    // MARK: - Properties
    private let viewModel: LocationDetailsViewModel
    private var nickNameTextField: UITextField!
    
    var onSave: ((LocationDetails) -> Void)?
    
    // MARK: - Initialization
    init(viewModel: LocationDetailsViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewController()
        setupUI()
        populateData()
    }
    
    // MARK: - Setup
    private func setupViewController() {
        view.backgroundColor = .systemBackground
        title = viewModel.locationTitle
        setupKeyboardDismissal()
    }
    
    private func setupKeyboardDismissal() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func setupUI() {
        let containerStack = createContainerStack()
        view.addSubview(containerStack)
        
        NSLayoutConstraint.activate([
            containerStack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            containerStack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            containerStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20)
        ])
    }
    
    // MARK: - UI Components
    private func createContainerStack() -> UIStackView {
        let detailsSection = createDetailsSection()
        let nickNameSection = createNicknameSection()
        
        let containerStack = UIStackView(arrangedSubviews: [detailsSection, nickNameSection])
        containerStack.axis = .vertical
        containerStack.spacing = 80
        containerStack.distribution = .fill
        containerStack.translatesAutoresizingMaskIntoConstraints = false
        
        return containerStack
    }
    
    private func createDetailsSection() -> UIStackView {
        let locationRow = createInfoRow(
            title: "Address:",
            value: viewModel.fullAddress,
            valueLines: 4
        )
        
        let aqiRow = createInfoRow(
            title: "AQI:",
            value: viewModel.aqiDisplayValue
        )
        
        let detailsStack = UIStackView(arrangedSubviews: [locationRow, aqiRow])
        detailsStack.axis = .vertical
        detailsStack.spacing = 20
        detailsStack.distribution = .fill
        
        return detailsStack
    }
    
    private func createInfoRow(title: String, value: String, valueLines: Int = 1) -> UIStackView {
        let titleLabel = createLabel(with: title, isBold: true)
        let valueLabel = createLabel(with: value, isBold: false, lines: valueLines)
        
        // Set a fixed width for title label to ensure alignment
        titleLabel.widthAnchor.constraint(equalToConstant: 80).isActive = true
        
        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.distribution = .fill
        stack.alignment = .top
        
        // Title label maintains its fixed width
        titleLabel.setContentHuggingPriority(.required, for: .horizontal)
        titleLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        // Value label expands to fill remaining space
        valueLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
        valueLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        
        return stack
    }
    
    private func createNicknameSection() -> UIStackView {
        nickNameTextField = UITextField()
        nickNameTextField.placeholder = "Enter nickname (max 20 characters)"
        nickNameTextField.borderStyle = .roundedRect
        nickNameTextField.returnKeyType = .done
        nickNameTextField.delegate = self
        nickNameTextField.autocorrectionType = .no
        
        var config = UIButton.Configuration.filled()
        config.title = "Save"
        config.baseBackgroundColor = .systemBlue
        config.baseForegroundColor = .white
        config.cornerStyle = .medium
        config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 20, bottom: 12, trailing: 20)
        
        let saveButton = UIButton(configuration: config)
        saveButton.addTarget(self, action: #selector(didTapSaveButton), for: .touchUpInside)
        
        let stack = UIStackView(arrangedSubviews: [nickNameTextField, saveButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.distribution = .fill
        
        return stack
    }
    
    private func createLabel(with text: String, isBold: Bool = false, lines: Int = 1) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = .label
        label.numberOfLines = lines
        label.font = isBold ? .boldSystemFont(ofSize: 18) : .systemFont(ofSize: 16)
        return label
    }
    
    // MARK: - Data Population
    private func populateData() {
        if let nickname = viewModel.currentNickname {
            nickNameTextField.text = nickname
        }
    }
    
    // MARK: - Actions
    @objc private func didTapSaveButton(_ sender: UIButton) {
        guard viewModel.isValidNickname(nickNameTextField.text) else {
            showAlert(title: "Invalid Input", message: "Please enter a valid nickname.")
            return
        }
        
        viewModel.updateNickname(nickNameTextField.text)
        let updatedDetails = viewModel.getUpdatedLocationDetails()
        onSave?(updatedDetails)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // MARK: - Helper Methods
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITextFieldDelegate
extension LocationDetailsViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // Get the current text
        let currentText = textField.text ?? ""
        
        // Calculate the new text after the change
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        
        // Limit to 20 characters
        return updatedText.count <= 20
    }
}
