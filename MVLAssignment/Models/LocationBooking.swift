//
//  LocationBooking.swift
//  MVLAssignment
//
//  Created by Vinayakam Y on 23/02/26.
//

import Foundation
import CoreLocation

struct LocationBooking {
    var locationA: LocationDetails?
    var locationB: LocationDetails?
}

enum LocationType {
    case locationA
    case locationB
}
