//
//  LocationBookingView.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 23/02/26.
//

import UIKit

enum BookButtonState {
    case setA
    case setB
    case book
    
    var title: String {
        switch self {
        case .setA: return "Set A"
        case .setB: return "Set B"
        case .book: return "Book"
        }
    }
}

protocol LocationBookingViewDelegate: AnyObject {
    func didTapLocationBookButton()
    func didTapLabelA()
    func didTapLabelB()
}

class LocationBookingView: UIView {
    
    private var labelA: UILabel!
    private var labelB: UILabel!
    private var bookButton: UIButton!
    private var bookButtonState: BookButtonState = .setA
    
    weak var delegate: LocationBookingViewDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        setupUI()
        setupTapGestures()
    }
    
    private func setupUI() {
        labelA = createLabel(text: "Location A")
        labelB = createLabel(text: "Location B")
        
        bookButton = createBookButton()
        
        let labelsStackView = createLabelsStackView()
        let mainStackView = createMainStackView(labelsStack: labelsStackView)
        addSubview(mainStackView)
        mainStackView.pinToSuperView(insets: UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8))
        
        configureContainerAppearance()
    }
    
    private func createLabel(text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = .secondaryLabel
        label.backgroundColor = .white
        label.isUserInteractionEnabled = true
        label.numberOfLines = 1
        return label
    }
    
    private func createBookButton() -> UIButton {
        let button = UIButton(type: .system)
        button.setTitleColor(.black, for: .normal)
        button.backgroundColor = .white
        button.widthAnchor.constraint(equalToConstant: 60).isActive = true
        button.addTarget(self, action: #selector(bookButtonTapped), for: .touchUpInside)
        return button
    }
    
    private func createLabelsStackView() -> UIStackView {
        let stackView = UIStackView(arrangedSubviews: [labelA, labelB])
        stackView.axis = .vertical
        stackView.distribution = .fillEqually
        stackView.spacing = 2
        stackView.backgroundColor = .clear
        return stackView
    }
    
    private func createMainStackView(labelsStack: UIStackView) -> UIStackView {
        let stackView = UIStackView(arrangedSubviews: [labelsStack, bookButton])
        stackView.axis = .horizontal
        stackView.distribution = .fillProportionally
        stackView.spacing = 2
        stackView.backgroundColor = .black
        return stackView
    }
    
    private func configureContainerAppearance() {
        backgroundColor = .white
        layer.borderColor = UIColor.black.cgColor
        layer.borderWidth = 2.0
    }
    
    private func setupTapGestures() {
        let tapGestureA = UITapGestureRecognizer(target: self, action: #selector(labelATapped))
        labelA.addGestureRecognizer(tapGestureA)
        
        let tapGestureB = UITapGestureRecognizer(target: self, action: #selector(labelBTapped))
        labelB.addGestureRecognizer(tapGestureB)
    }
    
    @objc private func labelATapped() {
        delegate?.didTapLabelA()
    }
    
    @objc private func labelBTapped() {
        delegate?.didTapLabelB()
    }
    
    @objc private func bookButtonTapped() {
        delegate?.didTapLocationBookButton()
    }
    
    func updateView(with locationData: LocationBooking) {
        updateButtonState(with: locationData)
        updateLabels(with: locationData)
    }
    
    private func updateButtonState(with locationData: LocationBooking) {
        if locationData.locationA == nil {
            bookButtonState = .setA
        } else if locationData.locationB == nil {
            bookButtonState = .setB
        } else {
            bookButtonState = .book
        }
        bookButton.setTitle(bookButtonState.title, for: .normal)
    }
    
    private func updateLabels(with locationData: LocationBooking) {
        if let locationA = locationData.locationA {
            labelA.text = locationA.displayText
            labelA.textColor = .label
        } else {
            labelA.text = "Location A"
            labelA.textColor = .secondaryLabel
        }
        
        if let locationB = locationData.locationB {
            labelB.text = locationB.displayText
            labelB.textColor = .label
        } else {
            labelB.text = "Location B"
            labelB.textColor = .secondaryLabel
        }
    }
}
