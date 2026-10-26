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
    
    // Error handling
    @State private var errorMessage: String = ""
    @State private var isShowingError: Bool = false
    
    // Selection shared by the list and the map
    @State private var selectedLocationID: BookshopLocation.ID?
    
    // Location and bookshop search
    @State private var locationProvider = LocationProvider()
    private let searchService = BookshopSearch()
    
    // List panel: where the title ends on screen, so the white panel starts under it
    @State private var titleBottom: CGFloat = 0
    
    // 2. ENVIRONMENT
    @Environment(\.colorScheme) private var colorScheme
    
    // 3. VIEW
    var body: some View {
        
        NavigationSplitView {
            
            // --- LIST OF BOOKSHOPS
            List(selection: $selectedLocationID) {
                
                // --- TITLE
                Section {
                    VStack(spacing: 4) {
                        Text("Bookshops")
                            .font(.largeTitle.bold())
                            .foregroundStyle(Color.brandOnSurface)
                        
                        Text("Near Your Location")
                            .font(.subheadline)
                            .foregroundStyle(Color.brandOnSurface.opacity(0.9))
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)
                    // gap between the title and the white panel
                    .padding(.bottom, 16)
                    // TITLE BOTTOM: measured in the list's own space, so it already moves with the scroll
                    .onGeometryChange(for: CGFloat.self) { proxy in
                        proxy.frame(in: .named("panelList")).maxY
                    } action: { newBottom in
                        titleBottom = newBottom
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                
                Section {
                    
                    ForEach(locations) { location in
                        BookshopRow(location: location)
                    }
                    
                } footer: {
                    
                    // --- LAST REFRESHED
                    // Tells the user the distances are from this time, hinting they can refresh
                    if let lastRefreshed, locations.isEmpty == false {
                        Text("Updated \(Self.refreshTimeFormatter.string(from: lastRefreshed)) (Pull down to refresh)")
                            .foregroundStyle(Color.brandSecondaryText)
                    }
                }
                .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            
            // LIST PANEL
            // White sheet with rounded top corners that starts under the title and scrolls with it.
            .background(alignment: .top) {
                UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24)
                    // Light: white sheet with a shadow. Dark: same colour as the screen, no shadow.
                    .fill(colorScheme == .dark ? Color.brandBackground : Color(.systemBackground))
                    .shadow(color: .black.opacity(colorScheme == .dark ? 0 : 0.1), radius: 8, y: -2)
                    .padding(.top, max(titleBottom + 12, 0))
                    .ignoresSafeArea(edges: [.top, .bottom])
            }
            .coordinateSpace(.named("panelList"))
            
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
            
            // BACKGROUND
            // Dark red behind the title in light mode, plain background in dark mode (same as MyBookshelvesView).
            .background(
                (colorScheme == .dark ? Color.brandBackground : Color.brandSurface)
                    .ignoresSafeArea()
            )
            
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
        .alert("Unable to Find Bookshops", isPresented: $isShowingError) {
            Button("Dismiss", role: .cancel) {}
        } message: {
            Text(errorMessage)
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
            errorMessage = error.localizedDescription
            isShowingError = true
            
            // Results from an earlier location no longer apply
            locations = []
            selectedLocationID = nil
        }
    }
}

// ADDITIONAL

/**
 BOOKSHOP ROW
 Displays a single bookshop location.
 */
private struct BookshopRow: View {
    
    // INPUT
    let location: BookshopLocation
    
    // ENVIRONMENT
    //DYNAMIC TYPING
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        
        //DYNAMIC TYPING
        // Distance drops below the shop name at accessibility sizes.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 4))
        
        return layout {
            
            Label {
                
                VStack(alignment: .leading, spacing: 2) {
                    
                    // --- LOCATION NAME
                    Text(location.title)
                        .font(.headline)
                    
                    // --- DISTANCE AWAY
                    Text("\(location.distanceText) away")
                        .font(.subheadline)
                        .foregroundStyle(Color.brandSecondaryText)
                        .monospacedDigit()
                }
                
            } icon: {
                
                // --- LOCATION ICON
                Image(systemName: "mappin.and.ellipse")
            }
            //DYNAMIC TYPING
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // --- VIEW IN MAP
            HStack(spacing: 4) {
                
                Text("View in Map")
                
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
            }
            .foregroundStyle(Color.brandSecondaryText)
        }
        .padding(.vertical, 2)
    }
}
