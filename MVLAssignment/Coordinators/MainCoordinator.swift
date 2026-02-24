//
//  MainCoordinator.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 22/02/26.
//

import UIKit

protocol Coordinator {
    var navigationController: UINavigationController { get set }
    func start()
}

class MainCoordinator: Coordinator {
    var navigationController: UINavigationController
    
    var locationVM: LocationViewModel!
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        showHomeFlow()
    }
    
    func showHomeFlow() {
        locationVM = LocationViewModel(coordinator: self)
        let locationVC = LocationViewController(viewModel: locationVM)
        
        navigationController.viewControllers = [locationVC]
    }
    
    func openLocationDetails(with details: LocationDetails) {
        let viewModel = LocationDetailsViewModel(locationDetails: details)
        let locatonDetailsVC = LocationDetailsViewController(viewModel: viewModel)
        locatonDetailsVC.onSave = { [weak self] locationDetails in
            self?.locationVM.updateLocation(with: locationDetails)
            self?.goBack()
        }
        navigationController.pushViewController(locatonDetailsVC, animated: true)
    }
    
    func showRideDetails(with booking: LocationBooking) {
        guard let locationA = booking.locationA,
              let locationB = booking.locationB else {
            return
        }
        
        // Show loading indicator (you can add this later)
        Task { @MainActor in
            do {
                // Call booking API
                let bookingService = BookingService()
                let response = try await bookingService.createBooking(
                    locationA: locationA,
                    locationB: locationB
                )
                
                // Create ViewModel with response
                let viewModel = RideDetailsViewModel(bookingResponse: response)
                let rideDetailsVC = RideDetailsViewController(viewModel: viewModel)
                navigationController.pushViewController(rideDetailsVC, animated: true)
                
            } catch {
                // Handle error (show alert)
                print("Booking failed: \(error.localizedDescription)")
                // TODO: Show error alert to user
            }
        }
    }
    
    func goBack() {
        navigationController.popViewController(animated: true)
    }
}
