//
//  RideDetailsViewModel.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 24/02/26.
//

import Foundation
import CoreLocation

class RideDetailsViewModel {
    // MARK: - Properties
    private let locationBooking: LocationBooking
    
    // MARK: - Initialization
    init(locationBooking: LocationBooking) {
        self.locationBooking = locationBooking
    }
    
    // MARK: - Location A Properties
    var locationAAddress: String {
        return locationBooking.locationA?.fullAddress ?? "N/A"
    }
    
    var locationAAQI: String {
        if let aqi = locationBooking.locationA?.aqi {
            return String(aqi)
        }
        return "--"
    }
    
    var locationANickname: String {
        return locationBooking.locationA?.nickName ?? "--"
    }
    
    var hasLocationA: Bool {
        return locationBooking.locationA != nil
    }
    
    // MARK: - Location B Properties
    var locationBAddress: String {
        return locationBooking.locationB?.fullAddress ?? "N/A"
    }
    
    var locationBAQI: String {
        if let aqi = locationBooking.locationB?.aqi {
            return String(aqi)
        }
        return "--"
    }
    
    var locationBNickname: String {
        return locationBooking.locationB?.nickName ?? "--"
    }
    
    var hasLocationB: Bool {
        return locationBooking.locationB != nil
    }
    
    // MARK: - Price Calculation
    var price: String {
        let calculatedPrice = calculatePrice()
        return String(format: "$%.2f", calculatedPrice)
    }
    
    // MARK: - Business Logic
    private func calculatePrice() -> Double {
        guard let locationA = locationBooking.locationA,
              let locationB = locationBooking.locationB else {
            return 0.0
        }
        
        // Calculate distance between two locations
        let distance = calculateDistance(
            from: locationA.location,
            to: locationB.location
        )
        
        // Base price calculation: $5 base + $2 per km
        let basePrice = 5.0
        let pricePerKm = 2.0
        let distancePrice = distance * pricePerKm
        
        // AQI surcharge: if average AQI > 100, add 10% surcharge
        let aqiSurcharge = calculateAQISurcharge(
            aqiA: locationA.aqi,
            aqiB: locationB.aqi
        )
        
        let totalPrice = basePrice + distancePrice + aqiSurcharge
        
        return totalPrice
    }
    
    private func calculateDistance(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        let locationA = CLLocation(latitude: from.latitude, longitude: from.longitude)
        let locationB = CLLocation(latitude: to.latitude, longitude: to.longitude)
        
        // Distance in kilometers
        let distanceInMeters = locationA.distance(from: locationB)
        let distanceInKm = distanceInMeters / 1000.0
        
        return distanceInKm
    }
    
    private func calculateAQISurcharge(aqiA: Int?, aqiB: Int?) -> Double {
        guard let aqiA = aqiA, let aqiB = aqiB else {
            return 0.0
        }
        
        let averageAQI = Double(aqiA + aqiB) / 2.0
        
        if averageAQI > 100 {
            // 10% surcharge if AQI is high
            let basePrice = 5.0
            return basePrice * 0.1
        }
        
        return 0.0
    }
    
    // MARK: - Validation
    func isValidRide() -> Bool {
        return hasLocationA && hasLocationB
    }
}
