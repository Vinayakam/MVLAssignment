//
//  LocationDetailsViewController.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 23/02/26.
//

import UIKit

class LocationDetailsViewController: UIViewController {
    var viewModel: LocationDetailsViewModel
    var nickNameTextField: UITextField!
    
    var onSave: ((LocationDetails) -> Void)?
    
    init(viewModel: LocationDetailsViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        self.view.backgroundColor = .systemBackground
    }
    
    func setupUI() {
        setupDetailsView()
    }
    
    func setupDetailsView() {
        let details = viewModel.locationDetails
        let locationTitle = details.type == .locationA ? "Location A" : "Location B"
        
        var aqiValue: String = ""
        if let aqi = details.aqi {
            aqiValue = String(aqi)
        } else {
            aqiValue = "--"
        }
        
        let locationTextLabel = createLabel(with: "\(locationTitle) :")
        locationTextLabel.font = .boldSystemFont(ofSize: 18)
        let locationValueLabel = createLabel(with: details.fullAddress ?? "")
        
        let aqiTextLabel = createLabel(with: "AQI :")
        aqiTextLabel.font = .boldSystemFont(ofSize: 18)
        let aqiValueLabel = createLabel(with: aqiValue)
        
        let locationHStack = UIStackView(arrangedSubviews: [locationTextLabel, locationValueLabel])
        locationHStack.axis = .horizontal
        locationHStack.spacing = 8
        locationHStack.distribution = .fillProportionally
        locationHStack.alignment = .top
        
        let aqiHStack = UIStackView(arrangedSubviews: [aqiTextLabel, aqiValueLabel])
        aqiHStack.axis = .horizontal
        aqiHStack.spacing = 8
        aqiHStack.distribution = .fillProportionally
        
        let detailsVStack = UIStackView(arrangedSubviews: [locationHStack, aqiHStack])
        detailsVStack.axis = .vertical
        detailsVStack.spacing = 20
        detailsVStack.distribution = .fillProportionally
        
        nickNameTextField = UITextField()
        nickNameTextField.placeholder = "Enter nick name"
        nickNameTextField.borderStyle = .roundedRect
        
        var config = UIButton.Configuration.filled()
        config.title = "Save"
        config.baseBackgroundColor = .systemBlue
        config.baseForegroundColor = .white
        config.cornerStyle = .medium
        let saveButton = UIButton(configuration: config)
        saveButton.addTarget(self, action: #selector(didTapSaveButton), for: .touchUpInside)
        
        let nickNameVStack = UIStackView(arrangedSubviews: [nickNameTextField, saveButton])
        nickNameVStack.axis = .vertical
        nickNameVStack.spacing = 20
        detailsVStack.distribution = .fillProportionally
        
        let containerVStack = UIStackView(arrangedSubviews: [detailsVStack, nickNameVStack])
        containerVStack.axis = .vertical
        containerVStack.spacing = 120
        containerVStack.distribution = .fillProportionally
        
        containerVStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(containerVStack)
        
        NSLayoutConstraint.activate([
            containerVStack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            containerVStack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            containerVStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20)
        ])
    }
    
    @objc func didTapSaveButton(_ sender: UIButton) {
        let nickName = nickNameTextField.text?.trimmingCharacters(in: .whitespaces)
        if let nickName, !nickName.isEmpty {
            viewModel.locationDetails.nickName = nickName
            onSave?(viewModel.locationDetails)
        }
    }
    
    func createLabel(with text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = .black
        label.numberOfLines = 4
        return label
    }

}
