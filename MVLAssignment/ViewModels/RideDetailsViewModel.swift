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
    private let bookingResponse: BookingResponse
    
    // MARK: - Initialization
    init(bookingResponse: BookingResponse) {
        self.bookingResponse = bookingResponse
    }
    
    // MARK: - Location A Properties
    var locationAAddress: String {
        return bookingResponse.a.name
    }
    
    var locationAAQI: String {
        if let aqi = bookingResponse.a.aqi {
            return String(aqi)
        }
        return "--"
    }
    
    var locationANickname: String {
        return bookingResponse.a.name
    }
    
    var locationACoordinates: String {
        return String(format: "%.6f, %.6f", bookingResponse.a.latitude, bookingResponse.a.longitude)
    }
    
    var hasLocationA: Bool {
        return true
    }
    
    // MARK: - Location B Properties
    var locationBAddress: String {
        return bookingResponse.b.name
    }
    
    var locationBAQI: String {
        if let aqi = bookingResponse.b.aqi {
            return String(aqi)
        }
        return "--"
    }
    
    var locationBNickname: String {
        return bookingResponse.b.name
    }
    
    var locationBCoordinates: String {
        return String(format: "%.6f, %.6f", bookingResponse.b.latitude, bookingResponse.b.longitude)
    }
    
    var hasLocationB: Bool {
        return true
    }
    
    // MARK: - Price
    var price: String {
        return String(format: "₩%.0f", bookingResponse.price)
    }
    
    // MARK: - Validation
    func isValidRide() -> Bool {
        return hasLocationA && hasLocationB
    }
}
