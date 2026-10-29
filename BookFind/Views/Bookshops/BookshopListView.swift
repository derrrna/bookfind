//
//  BookshopListView.swift
//  BookFind
//
//  Created by Danna Pabayo on 3/10/2026.
//

import SwiftUI

/**
 BookshopListView (list of nearby bookshops, with the map as the detail).
 */
struct BookshopListView: View {
    
    // Locations
    @State private var locations: [BookshopLocation] = []
    
    // When the list was last successfully refreshed
    @State private var lastRefreshed: Date?
    
    // Alert
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @State private var isShowingAlert: Bool = false
    
    // Selected location to view on map
    @State private var selectedLocationID: BookshopLocation.ID?
    
    // Location and bookshop search
    @State private var isSearching: Bool = false
    @State private var locationProvider = LocationProvider()
    private let searchService = BookshopSearch()
    
    var body: some View {
        
        NavigationSplitView {
            
            // --- LIST OF BOOKSHOPS
            List(selection: $selectedLocationID) {
                
                Section {
                    ForEach(locations) { location in
                        BookshopRow(location: location)
                            .cardRowStyle()
                    }
                    
                } header: {
                    
                    // --- LAST REFRESHED (right side of the header)
                    if let lastRefreshed, locations.isEmpty == false {
                        Text("Updated \(Self.refreshTimeFormatter.string(from: lastRefreshed)) (Pull down to refresh)")
                            .cardSectionCaption()
                    }
                }
                .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
            }
            .listStyle(.insetGrouped)
            .cardListLayout()
            
            // animation when the shops change after a refresh
            .animation(.default, value: locations.map(\.id))
            
            // PULL TO REFRESH: drag the list down to search again
            .refreshable {
                await findBookshops()
            }
            
            // IF NO LOCATIONS: spinner while searching, otherwise the empty message
            .overlay {
                if locations.isEmpty {
                    if isSearching {
                        ProgressView("Finding nearby bookshops…")
                    } else {
                        ContentUnavailableView(
                            "No Locations",
                            systemImage: "mappin.slash",
                            description: Text("Please enable location-use in Settings.")
                        )
                    }
                }
            }
            .brandScreenLayout(title: Text("Bookshops").bold())
            
        // --- MAP VIEW
        } detail: {
            
            BookshopsMapView(
                locations: locations,
                selectedLocationID: $selectedLocationID
            )
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle("View Map")
            
        }
        .navigationSplitViewStyle(.balanced)
        
        // FIND NEARBY BOOKSHOPS - run each time the tab opens
        .task {
            await findBookshops()
        }
        
        // ERROR ALERT
        .alert(alertTitle, isPresented: $isShowingAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    /**
     REFRESH TIME FORMATTER
     Formats the last-updated time as e.g. "4:39PM", the same on every phone.
     */
    private static let refreshTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        // Fixed locale so the format is exactly "h:mmAM/PM" regardless of region
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "h:mma"
        return formatter
    }()
    
    /**
     FIND BOOKSHOPS
     Gets the user's location, then searches for the nearest bookshops.
     Runs when the tab opens and when the user pulls the list down.
     */
    private func findBookshops() async {
        
        isSearching = true
        defer { isSearching = false }
        
        do {
            // Ask for location (permission popup the first time)
            let userLocation = try await locationProvider.requestLocation()
            
            // Search for bookshops near user
            locations = try await searchService.search(near: userLocation)
            lastRefreshed = Date()
            
        } catch is CancellationError {
            // Closed mid-search
        } catch {
            // An old request that was replaced after the tab closed: ignore it
            guard !Task.isCancelled else { return }
            
            // Location or search failed: show the error's message in the alert
            alertTitle = "Unable to Find Bookshops"
            alertMessage = error.localizedDescription
            isShowingAlert = true
            
            // Results from an earlier location no longer apply
            locations = []
            selectedLocationID = nil
        }
    }
}
