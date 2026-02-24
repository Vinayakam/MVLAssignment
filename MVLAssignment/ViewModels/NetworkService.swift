//
//  NetworkService.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 24/02/26.
//

import Foundation
import Alamofire
import CoreLocation

// MARK: - Network Service Protocol
protocol NetworkServiceProtocol {
    func request<T: Decodable>(
        _ endpoint: NetworkEndpoint,
        method: HTTPMethod,
        parameters: Parameters?,
        encoding: ParameterEncoding
    ) async throws -> T
    
    func request<T: Decodable>(
        urlString: String,
        method: HTTPMethod,
        parameters: Parameters?,
        encoding: ParameterEncoding
    ) async throws -> T
}

// MARK: - Network Endpoint
enum NetworkEndpoint {
    case reverseGeocode
    case airQuality
    case booking
    
    var baseURL: String {
        switch self {
        case .reverseGeocode:
            return "https://api.bigdatacloud.net/data/reverse-geocode-client"
        case .airQuality:
            return "https://api.waqi.info/feed"
        case .booking:
            return "https://api.example.com/books" // Replace with actual API URL
        }
    }
}

// MARK: - Network Error
enum NetworkError: LocalizedError {
    case invalidResponse
    case decodingFailed
    case requestFailed(String)
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid response from server"
        case .decodingFailed:
            return "Failed to decode response"
        case .requestFailed(let message):
            return "Request failed: \(message)"
        case .unknown:
            return "An unknown error occurred"
        }
    }
}

// MARK: - Network Service Implementation
class NetworkService: NetworkServiceProtocol {
    static let shared = NetworkService()
    
    private let session: Session
    
    init(session: Session = .default) {
        self.session = session
    }
    
    func request<T: Decodable>(
        _ endpoint: NetworkEndpoint,
        method: HTTPMethod = .get,
        parameters: Parameters? = nil,
        encoding: ParameterEncoding = URLEncoding.default
    ) async throws -> T {
        let urlString = endpoint.baseURL
        return try await request(
            urlString: urlString,
            method: method,
            parameters: parameters,
            encoding: encoding
        )
    }
    
    func request<T: Decodable>(
        urlString: String,
        method: HTTPMethod = .get,
        parameters: Parameters? = nil,
        encoding: ParameterEncoding = URLEncoding.default
    ) async throws -> T {
        let response = await session.request(
            urlString,
            method: method,
            parameters: parameters,
            encoding: encoding
        )
        .validate()
        .serializingDecodable(T.self)
        .response
        
        switch response.result {
        case .success(let data):
            return data
        case .failure(let error):
            if let statusCode = response.response?.statusCode {
                throw NetworkError.requestFailed("Status code: \(statusCode)")
            }
            throw NetworkError.requestFailed(error.localizedDescription)
        }
    }
}

// MARK: - API Response Models
struct ReverseGeocodeResponse: Sendable, Decodable {
    let latitude: Double
    let longitude: Double
    let locality: String?
    let localityInfo: LocalityInfo?
    let principalSubdivision: String?
    let countryName: String?
    let city: String?
    
    struct LocalityInfo: Sendable, Decodable {
        let administrative: [Administrative]?
        
        struct Administrative: Sendable, Decodable {
            let name: String?
            let description: String?
            let order: Int?
        }
    }
    
    var formattedAddress: String {
        var components: [String] = []
        
        if let locality = locality {
            components.append(locality)
        }
        
        if let city = city {
            components.append(city)
        }
        
        if let subdivision = principalSubdivision {
            components.append(subdivision)
        }
        
        if let country = countryName {
            components.append(country)
        }
        
        return components.isEmpty ? "Unknown Location" : components.joined(separator: ", ")
    }
    
    var cityName: String? {
        return city ?? locality ?? localityInfo?.administrative?.first(where: { $0.order == 8 || $0.order == 6 })?.name
    }
}

struct AQIResponse: Sendable, Decodable {
    let status: String
    let data: AQIData
    
    struct AQIData: Sendable, Decodable {
        let aqi: Int
    }
}
