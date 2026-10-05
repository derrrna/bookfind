//
//  BookshopListView.swift
//  BookFind
//
//  Created by Danna Pabayo on 3/10/2026.
//

import SwiftUI
import MapKit

/**
 Bookshop List View
 */
struct BookshopListView: View {
    
    @State private var locations = BookshopLocation.defaults
    @State private var selectedLocationID: BookshopLocation.ID?
    
    // Search
    @State private var locationProvider = LocationProvider()
    private let searchService = BookshopSearch()
    
    var body: some View {
        NavigationSplitView {
            
            // LIST OF BOOKSHOPS
            List(selection: $selectedLocationID) {
                ForEach(locations) { location in
                    BookshopRow(location: location)
                        .tag(location.id)
                }
            }
            // TITLE
            .navigationTitle("Bookshops Near You")
            
            // IF NO LOCATIONS
            .overlay {
                if locations.isEmpty {
                    ContentUnavailableView(
                        "No Locations",
                        systemImage: "mappin.slash",
                        description: Text("Test")
                    )
                }
            }
            
        // MAP VIEW
        } detail: {
        
            BookshopsMapView(
                locations: locations,
                selectedLocationID: $selectedLocationID
            )
            .navigationTitle("Bookshops Map")
            .navigationBarTitleDisplayMode(.inline)
            
        }
        .navigationSplitViewStyle(.balanced)
        
        // FINDING NEARBY BOOKSHOPS WITH MK
        .task {
            locationProvider.requestLocation { result in
                switch result {
                    
                // When user location is successfully provided
                case .success(let coordinate):
                    Task {
                        do {
                           let items = try await searchService.search(near: coordinate)
                           locations = items
                       } catch {
                           print("search failed:", error.localizedDescription)
                       }
                   }
                    //TODO: handle error later
               case .failure(let error):
                   print("location failed:", error.localizedDescription)
               }
            }
        }
    }
}

/**
 Displays a single bookshop location.
 */
private struct BookshopRow: View {
    
    // THE LOCATION
    let location: BookshopLocation
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(location.title)
                .font(.headline)
            
            Text(location.coordinateText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .padding(.vertical, 2)
    }
}
