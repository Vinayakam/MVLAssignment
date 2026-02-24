//
//  LocationDetails.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 22/02/26.
//

import Foundation
import CoreLocation

struct LocationDetails {
    let location: CLLocationCoordinate2D
    let city: String?
    let country: String?
    let fullAddress: String?
    var aqi: Int?
    var type: LocationType
    var nickName: String?
    
    var displayText: String {
        return nickName ?? fullAddress ?? "Set Location Here"
    }
}

nonisolated struct LocationResponse: Decodable {
    let status: String
    let data: LocationData
    
    struct LocationData: Decodable {
        let aqi: Int
    }
}


