//
//  BookshopSearch.swift
//  BookFind
//
//  Created by Danna Pabayo on 3/10/2026.
//

import MapKit

enum BookshopSearchError: LocalizedError {
    
    case noResults
    case throttled
    case unavailable
    
    var errorDescription: String? {
        switch self {
        case .noResults:   "No bookshops were found nearby."
        case .throttled:   "Too many searches. Please try again in a minute."
        case .unavailable: "Maps couldn't be reached. Please try again later."
        }
    }
}

/**
 BookshopSearch (finds nearby bookshops with MapKit, nearest first).
 */
struct BookshopSearch {
    
    private static let searchRadius: CLLocationDistance = 10_000
    private static let maximumShops = 5
    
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
            latitudinalMeters: Self.searchRadius,
            longitudinalMeters: Self.searchRadius
        )
        
        // MapKit then conducts the bookstore search asynchronously
        let response: MKLocalSearch.Response
        
        do {
            response = try await MKLocalSearch(request: request).start()
        } catch let error as MKError {
            switch error.code {
            case .placemarkNotFound: throw BookshopSearchError.noResults
            case .loadingThrottled:  throw BookshopSearchError.throttled
            default:                 throw BookshopSearchError.unavailable
            }
        }
        
        // The user's position, used to measure each shop's distance
        let origin = CLLocation(
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        )
        
        // once the shops come back, convert them (distance worked out once each)
        let shops = response.mapItems.compactMap { bookshop(from: $0, origin: origin) }
        
        // Sorts shops by their stored distance and then picks the first five
        let sorted = shops.sorted { $0.distanceToUser < $1.distanceToUser }

        return Array(sorted.prefix(Self.maximumShops))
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
