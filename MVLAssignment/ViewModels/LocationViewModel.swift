//
//  LocationViewModel.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 22/02/26.
//

import Foundation
import CoreLocation
import GoogleMaps
import Alamofire

protocol GeocodingServiceProtocol {
    func reverseGeocode(coordinate: CLLocationCoordinate2D) async throws -> LocationDetails?
}

protocol AQIServiceProtocol {
    func fetchAQI(for city: String) async throws -> Int?
}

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
        guard var locationDetails = try? await geocodingService.reverseGeocode(coordinate: coordinate) else {
            return nil
        }
        
        locationDetails.type = type
        if let city = locationDetails.city,
           let aqi = try? await aqiService.fetchAQI(for: city) {
            locationDetails.aqi = aqi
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

// MARK: - Geocoding Service
class GeocodingService: GeocodingServiceProtocol {
    func reverseGeocode(coordinate: CLLocationCoordinate2D) async throws -> LocationDetails? {
        let geocoder = GMSGeocoder()
        
        return try await withCheckedThrowingContinuation { continuation in
            geocoder.reverseGeocodeCoordinate(coordinate) { response, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let address = response?.firstResult(),
                      let lines = address.lines else {
                    continuation.resume(returning: nil)
                    return
                }
                
                let fullAddress = lines.joined(separator: ", ")
                let locationDetails = LocationDetails(
                    location: coordinate,
                    city: address.locality,
                    country: address.country,
                    fullAddress: fullAddress,
                    aqi: nil,
                    type: .locationA, // Default, will be overridden
                    nickName: nil
                )
                
                continuation.resume(returning: locationDetails)
            }
        }
    }
}

// MARK: - AQI Service
class AQIService: AQIServiceProtocol {
    private let apiToken = "98e49f101a445608f991b0d19524a4b49a678ea2"
    private let baseURL = "https://api.waqi.info/feed"
    
    func fetchAQI(for city: String) async throws -> Int? {
        let urlString = "\(baseURL)/\(city)/?token=\(apiToken)"
        
        let response = await AF.request(urlString)
            .serializingDecodable(LocationResponse.self)
            .response
        
        let data = try response.result.get()
        return data.data.aqi
    }
}

