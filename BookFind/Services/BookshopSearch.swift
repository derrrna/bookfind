//
//  BookshopSearch.swift
//  BookFind
//
//  Created by Danna Pabayo on 3/10/2026.
//

import MapKit

/**
 MapKit as API to grab "bookstore" search results.
 */
struct BookshopSearch {
    
    /**
     Finds bookshop map items near the given coordinate.
     Uses MapKit to find nearby bookshops.
     */
    func search(near coordinate: CLLocationCoordinate2D) async throws -> [BookshopLocation] {
        
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "bookstore"
        
        //TODO: edit 5km benchmark later
        request.region = MKCoordinateRegion (
            center: coordinate,
            latitudinalMeters: 5_000,
            longitudinalMeters: 5_000
        )
        
        // MapKit then conducts the bookstore search asynchronously
        let response = try await MKLocalSearch(request: request).start()
        
        // once the shops come back
        let shops = response.mapItems.compactMap(bookshop(from:))

        let origin = CLLocation(
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        )
        
        
        // Sorts shops by distance and then picks the first five
        let sorted = shops.sorted { first, second in
            origin.distance(from: CLLocation(latitude: first.latitude, longitude: first.longitude))
            < origin.distance(from: CLLocation(latitude: second.latitude, longitude: second.longitude))
        }

        return Array(sorted.prefix(5))
    }
    
    /**
     Converts a MapKit result into the app's own model.
     Returns nil for results with no name, which cannot be displayed.
     */
    private func bookshop(from mapItem: MKMapItem) -> BookshopLocation? {

        guard let name = mapItem.name else { return nil }

        return BookshopLocation(
            title: name,
            subtitle: "",
            latitude: mapItem.location.coordinate.latitude,
            longitude: mapItem.location.coordinate.longitude
        )
    }
    
}
