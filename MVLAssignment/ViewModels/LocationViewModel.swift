//
//  LocationViewModel.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 22/02/26.
//

import Foundation
import CoreLocation

class LocationViewModel {
    private weak var coordinator: MainCoordinator?
    private let geocodingService: GeocodingServiceProtocol
    private let aqiService: AQIServiceProtocol
    
    private(set) var locationBookingData = LocationBooking()
    
    init(
        coordinator: MainCoordinator,
        geocodingService: GeocodingServiceProtocol = GeocodingService(),
        aqiService: AQIServiceProtocol = AQIService()
    ) {
        self.coordinator = coordinator
        self.geocodingService = geocodingService
        self.aqiService = aqiService
    }
    
    func openLocationDetails(with details: LocationDetails) {
        coordinator?.openLocationDetails(with: details)
    }
    
    func updateLocation(with newData: LocationDetails) {
        switch newData.type {
        case .locationA:
            locationBookingData.locationA = newData
        case .locationB:
            locationBookingData.locationB = newData
        }
    }
    
    func fetchLocationDetails(
        for coordinate: CLLocationCoordinate2D,
        type: LocationType
    ) async -> LocationDetails? {
        print("🔍 Fetching location details for coordinate: \(coordinate.latitude), \(coordinate.longitude)")
        
        guard var locationDetails = try? await geocodingService.reverseGeocode(coordinate: coordinate) else {
            print("❌ Failed to geocode location")
            return nil
        }
        
        locationDetails.type = type
        print("📍 Geocoded city: \(locationDetails.city ?? "Unknown")")
        
        if let city = locationDetails.city {
            print("🌫️ Fetching AQI for city: \(city)")
            if let aqi = try? await aqiService.fetchAQI(for: city) {
                locationDetails.aqi = aqi
                print("✅ AQI fetched: \(aqi)")
            } else {
                print("⚠️ Failed to fetch AQI for \(city)")
            }
        }
        
        return locationDetails
    }
    
    func fetchAQIForCity(_ city: String) async -> Int? {
        return try? await aqiService.fetchAQI(for: city)
    }
    
    func setLocationA(_ location: LocationDetails?) {
        locationBookingData.locationA = location
    }
    
    func setLocationB(_ location: LocationDetails?) {
        locationBookingData.locationB = location
    }
    
    func getCurrentLocationType() -> LocationType {
        if locationBookingData.locationA == nil {
            return .locationA
        } else {
            return .locationB
        }
    }
    
    func shouldShowBookButton() -> Bool {
        return locationBookingData.locationA != nil && locationBookingData.locationB != nil
    }
}

