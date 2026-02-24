//
//  LocationViewController.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 22/02/26.
//

import UIKit
import GoogleMaps
import CoreLocation

class LocationViewController: UIViewController {
    
    private let viewModel: LocationViewModel
    private var mapView: GMSMapView!
    private var locationManager: CLLocationManager!
    private var isMapCentered = false
    private var locationBookingView: LocationBookingView!
    private var aqiValueLabel: UILabel!
    
    private let markerImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "mappin.and.ellipse")
        imageView.tintColor = .red
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    init(viewModel: LocationViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupMapView()
        setupLocationManager()
        setupUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateBookingViewWithCurrentData()
    }
    
    private func setupMapView() {
        mapView = GMSMapView(options: .init())
        mapView.delegate = self
        mapView.camera = GMSCameraPosition(latitude: 0, longitude: 0, zoom: 1.0)
        mapView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mapView)
        mapView.pinToSuperView()
    }
    
    private func setupUI() {
        setupAQIView()
        setupLocationBookingView()
        setupMarkerImageView()
    }
    
    private func setupMarkerImageView() {
        view.addSubview(markerImageView)
        
        NSLayoutConstraint.activate([
            markerImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            markerImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            markerImageView.widthAnchor.constraint(equalToConstant: 40),
            markerImageView.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    private func setupLocationBookingView() {
        locationBookingView = LocationBookingView()
        locationBookingView.delegate = self
        locationBookingView.updateView(with: viewModel.locationBookingData)
        view.addSubview(locationBookingView)
        
        locationBookingView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            locationBookingView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            locationBookingView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            locationBookingView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }
    
    private func setupAQIView() {
        let aqiTextLabel = UILabel()
        aqiTextLabel.text = "AQI:"
        aqiTextLabel.textColor = .white
        
        aqiValueLabel = UILabel()
        aqiValueLabel.text = "---"
        aqiValueLabel.textColor = .white
        
        let stackView = UIStackView(arrangedSubviews: [aqiTextLabel, aqiValueLabel])
        stackView.axis = .horizontal
        stackView.distribution = .fill
        stackView.spacing = 8
        
        stackView.backgroundColor = .black.withAlphaComponent(0.5)
        stackView.layer.cornerRadius = 12
        stackView.clipsToBounds = true

        stackView.isLayoutMarginsRelativeArrangement = true
        stackView.layoutMargins = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
        
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 0),
            stackView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            stackView.widthAnchor.constraint(equalToConstant: 100)
        ])
    }
    
    private func setupLocationManager() {
        locationManager = CLLocationManager()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    
    // MARK: - Helper Methods
    private func getCenterCoordinate() -> CLLocationCoordinate2D {
        let centerPoint = mapView.center
        return mapView.projection.coordinate(for: centerPoint)
    }
    
    private func updateBookingViewWithCurrentData() {
        locationBookingView.updateView(with: viewModel.locationBookingData)
    }
    
    private func updateAQIDisplay(with aqi: Int?) {
        if let aqi = aqi {
            aqiValueLabel.text = String(aqi)
        } else {
            aqiValueLabel.text = "---"
        }
    }
    
    // MARK: - Actions
    private func handleLocationBooking() async {
        guard !viewModel.shouldShowBookButton() else {
            // Both locations are already set
            return
        }
        
        let centerCoordinate = getCenterCoordinate()
        let locationType = viewModel.getCurrentLocationType()
        
        guard let locationDetails = await viewModel.fetchLocationDetails(
            for: centerCoordinate,
            type: locationType
        ) else {
            // TODO: Show error to user
            return
        }
        
        // Update view model with new location
        switch locationType {
        case .locationA:
            viewModel.setLocationA(locationDetails)
        case .locationB:
            viewModel.setLocationB(locationDetails)
        }
        
        // Update UI
        updateBookingViewWithCurrentData()
    }
    
    private func updateAQIForCurrentLocation() async {
        let centerCoordinate = getCenterCoordinate()
        
        guard let locationDetails = await viewModel.fetchLocationDetails(
            for: centerCoordinate,
            type: .locationA // Type doesn't matter here, just fetching AQI
        ) else {
            updateAQIDisplay(with: nil)
            return
        }
        
        updateAQIDisplay(with: locationDetails.aqi)
    }
    
}

// MARK: - LocationBookingViewDelegate
extension LocationViewController: LocationBookingViewDelegate {
    func didTapLocationBookButton() {
        // Check if both locations are set (Book button clicked)
        if viewModel.shouldShowBookButton() {
            // Show ride details screen
            viewModel.showRideDetails()
        } else {
            // Set location A or B
            Task { @MainActor in
                await handleLocationBooking()
            }
        }
    }
    
    func didTapLabelA() {
        if let locationA = viewModel.locationBookingData.locationA {
            viewModel.openLocationDetails(with: locationA)
        }
    }
    
    func didTapLabelB() {
        if let locationB = viewModel.locationBookingData.locationB {
            viewModel.openLocationDetails(with: locationB)
        }
    }
}

// MARK: - GMSMapViewDelegate
extension LocationViewController: GMSMapViewDelegate {
    func mapView(_ mapView: GMSMapView, idleAt position: GMSCameraPosition) {
        Task { @MainActor in
            await updateAQIForCurrentLocation()
        }
    }
    
    func mapView(_ mapView: GMSMapView, willMove gesture: Bool) {
        if gesture {
            updateAQIDisplay(with: nil)
        }
    }
}

// MARK: - CLLocationManagerDelegate
extension LocationViewController: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        if !isMapCentered {
            let cameraUpdate = GMSCameraUpdate.setTarget(location.coordinate, zoom: 12.0)
            mapView.animate(with: cameraUpdate)
            isMapCentered = true
            
            locationManager.stopUpdatingLocation()
        }
    }
}

// MARK: - UIView Extensions
extension UIView {
    func pinToSuperView(insets: UIEdgeInsets = .zero) {
        guard let view = self.superview else { return }
        pinToEdges(of: view, insets: insets)
    }
    
    func pinToEdges(of view: UIView, insets: UIEdgeInsets = .zero) {
        self.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            self.topAnchor.constraint(equalTo: view.topAnchor, constant: insets.top),
            self.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: insets.left),
            self.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -insets.right),
            self.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -insets.bottom)
        ])
    }
}

