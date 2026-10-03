//
//  BookshopLocation.swift
//  BookFind
//
//  Created by Danna Pabayo on 3/10/2026.
//

import CoreLocation
import Foundation

struct BookshopLocation: Identifiable, Equatable {
    
    // INFORMATION
    let id = UUID()
    let title: String
    let subtitle: String
    
    // COORDINATES
    let latitude: Double
    let longitude: Double
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var coordinateText: String {
        String(format: "%.6f, %.6f", latitude, longitude)
    }
    
    // DEFAULTS - TESTS
    static let defaults = [
        BookshopLocation(
            title: "Readings Carlton",
            subtitle: "Bookshop in Carlton",
            latitude: -37.7979994,
            longitude: 144.9671100),
        
        BookshopLocation(
            title: "Paperback Bookshop",
            subtitle: "Bookshop in Melbourne",
            latitude: -37.8115,
            longitude: 144.9714)
    ]
    
}
