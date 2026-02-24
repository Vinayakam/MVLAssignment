//
//  LocationServices.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 24/02/26.
//

import Foundation
import CoreLocation
import Alamofire

// MARK: - Service Protocols
protocol GeocodingServiceProtocol {
    func reverseGeocode(coordinate: CLLocationCoordinate2D) async throws -> LocationDetails?
}

protocol AQIServiceProtocol {
    func fetchAQI(for city: String) async throws -> Int?
}

// MARK: - Geocoding Service
class GeocodingService: GeocodingServiceProtocol {
    private let networkService: NetworkServiceProtocol
    
    init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }
    
    func reverseGeocode(coordinate: CLLocationCoordinate2D) async throws -> LocationDetails? {
        let parameters: Parameters = [
            "latitude": coordinate.latitude,
            "longitude": coordinate.longitude,
            "localityLanguage": "en"
        ]
        
        let response: ReverseGeocodeResponse = try await networkService.request(
            .reverseGeocode,
            method: .get,
            parameters: parameters,
            encoding: URLEncoding.default
        )
        
        // Extract top 2 administrative names by order
        let cityName = extractTopTwoAdministrativeNames(from: response)
        
        let locationDetails = LocationDetails(
            location: coordinate,
            city: cityName,
            country: response.countryName,
            fullAddress: response.formattedAddress,
            aqi: nil,
            type: .locationA, // Default, will be overridden
            nickName: nil
        )
        
        return locationDetails
    }
    
    // MARK: - Helper Methods
    private func extractTopTwoAdministrativeNames(from response: ReverseGeocodeResponse) -> String? {
        // Get administrative array from localityInfo
        guard let administrative = response.localityInfo?.administrative,
              !administrative.isEmpty else {
            // Fallback to original logic if no administrative data
            return response.cityName
        }
        
        // Sort by order in descending order (highest first)
        let sortedAdmin = administrative
            .filter { $0.order != nil && $0.name != nil } // Filter out entries without order or name
            .sorted { ($0.order ?? 0) > ($1.order ?? 0) }
        
        // Take top 2
        let topTwo = sortedAdmin.prefix(2)
        
        // Extract names and join with comma
        let names = topTwo.compactMap { $0.name }
        
        if names.isEmpty {
            return response.cityName // Fallback
        }
        
        return names.joined(separator: ", ")
    }
}

// MARK: - AQI Service
class AQIService: AQIServiceProtocol {
    private let networkService: NetworkServiceProtocol
    private let apiToken = "98e49f101a445608f991b0d19524a4b49a678ea2"
    
    init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }
    
    func fetchAQI(for city: String) async throws -> Int? {
        // Construct the full URL with city and token
        let urlString = "\(NetworkEndpoint.airQuality.baseURL)/\(city)/?token=\(apiToken)"
        
        // Use the network service with custom URL
        let response: AQIResponse = try await networkService.request(
            urlString: urlString,
            method: .get,
            parameters: nil,
            encoding: URLEncoding.default
        )
        
        return response.data.aqi
    }
}
