//
//  BookshopLocation.swift
//  BookFind
//
//  Created by Danna Pabayo on 3/10/2026.
//

import CoreLocation
import Foundation
import MapKit

/**
 Represents a bookshop location (not saved).
 */
struct BookshopLocation: Identifiable, Equatable {
   
    // ID
    var id: String {
        "\(title)|\(latitude)|\(longitude)"
    }
    
    let title: String
    let distanceToUser: Double
    
    // Coordinates
    let latitude: Double
    let longitude: Double
    
    // As a location object
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    // Formatted distance text, e.g. "1.2 km away"
    var formattedDistance: String {
        let distance = Measurement(value: distanceToUser, unit: UnitLength.meters)
            .formatted(.measurement(width: .abbreviated, usage: .road))
        return "\(distance) away"
    }
    
    // MAP ITEM: this bookshop as a MapKit item, for opening in the Maps app
    var mapItem: MKMapItem {
        
        let mapItem = MKMapItem(
            location: CLLocation(latitude: latitude, longitude: longitude),
            address: nil
        )
        mapItem.name = title
        return mapItem
        
    }
}
