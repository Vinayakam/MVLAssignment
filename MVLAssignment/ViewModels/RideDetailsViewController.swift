//
//  RideDetailsViewController.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 24/02/26.
//

import UIKit

class RideDetailsViewController: UIViewController {
    // MARK: - Properties
    private let viewModel: RideDetailsViewModel
    
    // MARK: - Initialization
    init(viewModel: RideDetailsViewModel) {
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
    }
    
    // MARK: - Setup
    private func setupViewController() {
        view.backgroundColor = .systemGroupedBackground
        title = "Ride Details"
    }
    
    private func setupUI() {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        let containerStack = createContainerStack()
        scrollView.addSubview(containerStack)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            containerStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            containerStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            containerStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            containerStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            containerStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])
    }
    
    // MARK: - UI Components
    private func createContainerStack() -> UIStackView {
        let locationABlock = createLocationBlock(
            title: "Location A",
            address: viewModel.locationAAddress,
            aqi: viewModel.locationAAQI,
            nickname: viewModel.locationANickname
        )
        
        let locationBBlock = createLocationBlock(
            title: "Location B",
            address: viewModel.locationBAddress,
            aqi: viewModel.locationBAQI,
            nickname: viewModel.locationBNickname
        )
        
        let priceBlock = createPriceBlock()
        
        let stack = UIStackView(arrangedSubviews: [locationABlock, locationBBlock, priceBlock])
        stack.axis = .vertical
        stack.spacing = 16
        stack.distribution = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        return stack
    }
    
    private func createLocationBlock(title: String, address: String, aqi: String, nickname: String) -> UIView {
        // Container card view
        let cardView = createCardView()
        
        // Header
        let headerLabel = createLabel(with: title, isBold: true, size: 18)
        headerLabel.textColor = .label
        
        // Content rows
        let addressRow = createInfoRow(label: "Address:", value: address, valueLines: 3)
        let aqiRow = createInfoRow(label: "AQI:", value: aqi)
        let nicknameRow = createInfoRow(label: "Nickname:", value: nickname)
        
        // Stack all elements
        let contentStack = UIStackView(arrangedSubviews: [headerLabel, addressRow, aqiRow, nicknameRow])
        contentStack.axis = .vertical
        contentStack.spacing = 12
        contentStack.distribution = .fill
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        
        cardView.addSubview(contentStack)
        
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16)
        ])
        
        return cardView
    }
    
    private func createPriceBlock() -> UIView {
        // Container card view
        let cardView = createCardView()
        
        // Price row
        let priceRow = createInfoRow(label: "Price:", value: viewModel.price)
        priceRow.translatesAutoresizingMaskIntoConstraints = false
        
        cardView.addSubview(priceRow)
        
        NSLayoutConstraint.activate([
            priceRow.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            priceRow.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            priceRow.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            priceRow.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16)
        ])
        
        return cardView
    }
    
    private func createCardView() -> UIView {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.1
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }
    
    private func createInfoRow(label: String, value: String, valueLines: Int = 1) -> UIStackView {
        let labelLabel = createLabel(with: label, isBold: true, size: 16)
        let valueLabel = createLabel(with: value, isBold: false, size: 16, lines: valueLines)
        
        // Set fixed width for label to ensure alignment
        labelLabel.widthAnchor.constraint(equalToConstant: 90).isActive = true
        
        let stack = UIStackView(arrangedSubviews: [labelLabel, valueLabel])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.distribution = .fill
        stack.alignment = .top
        
        // Priority settings
        labelLabel.setContentHuggingPriority(.required, for: .horizontal)
        labelLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        valueLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
        valueLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        
        return stack
    }
    
    private func createLabel(with text: String, isBold: Bool, size: CGFloat = 16, lines: Int = 1) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = .label
        label.numberOfLines = lines
        label.font = isBold ? .boldSystemFont(ofSize: size) : .systemFont(ofSize: size)
        return label
    }
}
