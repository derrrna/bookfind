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
    
    // 1. STATE VARIABLES
    
    // Locations
    @State private var locations: [BookshopLocation] = []
    // True while a location request or search is running (shows the spinner)
    @State private var isSearching: Bool = false
    // When the list was last successfully refreshed (shown under the list)
    @State private var lastRefreshed: Date?
    
    // Alert
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @State private var isShowingAlert: Bool = false
    
    // Selection shared by the list and the map
    @State private var selectedLocationID: BookshopLocation.ID?
    
    // Location and bookshop search
    @State private var locationProvider = LocationProvider()
    private let searchService = BookshopSearch()
    
    // 2. ENVIRONMENT
    
    // 3. VIEW
    var body: some View {
        
        NavigationSplitView {
            
            // --- LIST OF BOOKSHOPS
            List(selection: $selectedLocationID) {
                
                Section {
                    
                    ForEach(locations) { location in
                        BookshopRow(location: location)
                            // CARD: shared card row style from CardStyles (same as the BookshelfView books)
                            .cardRowStyle()
                    }
                    
                } header: {
                    
                    // --- LAST REFRESHED (right side of the header)
                    // Tells the user the distances are from this time, hinting they can refresh
                    if let lastRefreshed, locations.isEmpty == false {
                        Text("Updated \(Self.refreshTimeFormatter.string(from: lastRefreshed)) (Pull down to refresh)")
                            // CAPTION: shared section caption style from CardStyles
                            .cardSectionCaption()
                    }
                }
                .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
            }
            .listStyle(.insetGrouped)
            // LIST LAYOUT: shared card list layout from CardStyles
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
            
            // TITLE, PANEL AND BACKGROUND: shared layout from ListStyles (same as MyBookshelvesView)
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
        
        // FIND NEARBY BOOKSHOPS - each time the tab opens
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
        
        // Spinner on while finding the location and searching
        isSearching = true
        defer { isSearching = false }
        
        do {
            // Ask for location (permission popup the first time)
            let userLocation = try await locationProvider.requestLocation()
            
            // Search for bookshops near it
            locations = try await searchService.search(near: userLocation)
            lastRefreshed = Date()
            
        } catch is CancellationError {
            // Tab was closed mid-search. Nothing to show.
            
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
