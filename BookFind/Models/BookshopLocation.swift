//
//  BookshopLocation.swift
//  BookFind
//
//  Created by Danna Pabayo on 3/10/2026.
//

import CoreLocation
import Foundation

/**
 BookshopLocation (one bookshop found by the search).
 */
struct BookshopLocation: Identifiable, Equatable {
    
    // INFORMATION
    let title: String
    
    // DISTANCE TO USER
    let distanceToUser: Double
    
    // COORDINATES
    let latitude: Double
    let longitude: Double
    
    // ID
    var id: String {
        "\(title)|\(latitude)|\(longitude)"
    }
    
    // convert into location object
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    // DISTANCE TEXT
    var distanceText: String {
        Measurement(value: distanceToUser, unit: UnitLength.meters)
            .formatted(.measurement(width: .abbreviated, usage: .road))
    }
}
