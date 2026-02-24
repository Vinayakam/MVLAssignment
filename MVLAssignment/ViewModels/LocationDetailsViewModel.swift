//
//  LocationDetailsViewModel.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 23/02/26.
//

import Foundation

class LocationDetailsViewModel {
    // MARK: - Properties
    private(set) var locationDetails: LocationDetails
    
    // MARK: - Initialization
    init(locationDetails: LocationDetails) {
        self.locationDetails = locationDetails
    }
    
    // MARK: - Computed Properties for View
    var locationTitle: String {
        return locationDetails.type == .locationA ? "Location A" : "Location B"
    }
    
    var fullAddress: String {
        return locationDetails.fullAddress ?? "Unknown Location"
    }
    
    var aqiDisplayValue: String {
        if let aqi = locationDetails.aqi {
            return String(aqi)
        } else {
            return "--"
        }
    }
    
    var hasAQI: Bool {
        return locationDetails.aqi != nil
    }
    
    var currentNickname: String? {
        return locationDetails.nickName
    }
    
    // MARK: - Business Logic
    func updateNickname(_ nickname: String?) {
        let trimmedNickname = nickname?.trimmingCharacters(in: .whitespaces)
        if let trimmedNickname, !trimmedNickname.isEmpty {
            locationDetails.nickName = trimmedNickname
        }
    }
    
    func isValidNickname(_ nickname: String?) -> Bool {
        guard let nickname = nickname?.trimmingCharacters(in: .whitespaces) else {
            return false
        }
        return !nickname.isEmpty
    }
    
    func getUpdatedLocationDetails() -> LocationDetails {
        return locationDetails
    }
}
