//
//  BookshopSearch.swift
//  BookFind
//
//  Created by Danna Pabayo on 3/10/2026.
//

import MapKit

//TODO: errors?

/**
 BookshopSearch (finds nearby bookshops with MapKit, nearest first).
 */
struct BookshopSearch {
    
    /**
     SEARCH
     Finds bookshop map items near the given coordinate.
     Uses MapKit to find nearby bookshops.
     */
    func search(near coordinate: CLLocationCoordinate2D) async throws -> [BookshopLocation] {
        
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "bookstore"
        // Places only, no plain street addresses
        request.resultTypes = .pointOfInterest
        
        // Finds within 5km radius
        request.region = MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: 5_000,
            longitudinalMeters: 5_000
        )
        
        // MapKit then conducts the bookstore search asynchronously
        let response = try await MKLocalSearch(request: request).start()
        
        // The user's position, used to measure each shop's distance
        let origin = CLLocation(
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        )
        
        // once the shops come back, convert them (distance worked out once each)
        let shops = response.mapItems.compactMap { bookshop(from: $0, origin: origin) }
        
        // Sorts shops by their stored distance and then picks the first five
        let sorted = shops.sorted { $0.distanceToUser < $1.distanceToUser }

        return Array(sorted.prefix(5))
    }
    
    /**
     BOOKSHOP FROM MAP ITEM
     Converts a MapKit result into the app's own model, with its distance
     from the user. Returns nil for results with no name, which cannot be displayed.
     */
    private func bookshop(from mapItem: MKMapItem, origin: CLLocation) -> BookshopLocation? {

        guard let name = mapItem.name else { return nil }

        return BookshopLocation(
            title: name,
            distanceToUser: origin.distance(from: mapItem.location),
            latitude: mapItem.location.coordinate.latitude,
            longitude: mapItem.location.coordinate.longitude
        )
    }
}
