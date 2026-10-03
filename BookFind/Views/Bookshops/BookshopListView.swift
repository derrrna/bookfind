//
//  BookshopListView.swift
//  BookFind
//
//  Created by Danna Pabayo on 3/10/2026.
//

import SwiftUI

/**
 Bookshop List View
 */
struct BookshopListView: View {
    
    @State private var locations = BookshopLocation.defaults
    @State private var selectedLocationID: BookshopLocation.ID?
    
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
