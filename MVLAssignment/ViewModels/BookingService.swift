//
//  BookingService.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 24/02/26.
//

import Foundation
import CoreLocation

// MARK: - Booking API Models
struct BookingLocation: Codable, Sendable {
    let latitude: Double
    let longitude: Double
    let aqi: Int?
    let name: String
    
    init(from locationDetails: LocationDetails) {
        self.latitude = locationDetails.location.latitude
        self.longitude = locationDetails.location.longitude
        self.aqi = locationDetails.aqi
        self.name = locationDetails.displayText
    }
}

struct BookingRequest: Codable, Sendable {
    let a: BookingLocation
    let b: BookingLocation
}

struct BookingResponse: Codable, Sendable {
    let a: BookingLocation
    let b: BookingLocation
    let price: Double
}

// MARK: - Booking Service Protocol
protocol BookingServiceProtocol {
    func createBooking(locationA: LocationDetails, locationB: LocationDetails) async throws -> BookingResponse
}

// MARK: - Booking Service Implementation
class BookingService: BookingServiceProtocol {
    private let networkService: NetworkServiceProtocol
    
    init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }
    
    func createBooking(locationA: LocationDetails, locationB: LocationDetails) async throws -> BookingResponse {
        // Create request body
        let request = BookingRequest(
            a: BookingLocation(from: locationA),
            b: BookingLocation(from: locationB)
        )
        
        // For now, use mock service since server is not implemented
        return try await MockBookingService.shared.createBooking(request: request)
        
        // Uncomment when real API is ready:
        /*
        let response: BookingResponse = try await networkService.requestWithBody(
            endpoint: .booking,
            method: .post,
            body: request
        )
        return response
        */
    }
}

// MARK: - Mock Booking Service
class MockBookingService {
    static let shared = MockBookingService()
    
    private init() {}
    
    func createBooking(request: BookingRequest) async throws -> BookingResponse {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        
        // Calculate mock price based on distance and AQI
        let price = calculateMockPrice(from: request)
        
        // Return mock response
        return BookingResponse(
            a: request.a,
            b: request.b,
            price: price
        )
    }
    
    private func calculateMockPrice(from request: BookingRequest) -> Double {
        // Calculate distance
        let locationA = CLLocation(latitude: request.a.latitude, longitude: request.a.longitude)
        let locationB = CLLocation(latitude: request.b.latitude, longitude: request.b.longitude)
        let distanceInMeters = locationA.distance(from: locationB)
        let distanceInKm = distanceInMeters / 1000.0
        
        // Base price calculation
        let basePrice = 5000.0 // 5000 won base
        let pricePerKm = 2000.0 // 2000 won per km
        let distancePrice = distanceInKm * pricePerKm
        
        // AQI surcharge
        var aqiSurcharge = 0.0
        if let aqiA = request.a.aqi, let aqiB = request.b.aqi {
            let averageAQI = Double(aqiA + aqiB) / 2.0
            if averageAQI > 100 {
                aqiSurcharge = basePrice * 0.1 // 10% surcharge
            }
        }
        
        let totalPrice = basePrice + distancePrice + aqiSurcharge
        
        // Round to nearest 100 won
        return round(totalPrice / 100) * 100
    }
}
