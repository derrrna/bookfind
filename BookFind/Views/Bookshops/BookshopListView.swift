//
//  BookshopListView.swift
//  BookFind
//
//  Created by Danna Pabayo on 3/10/2026.
//

import MapKit
import SwiftUI

/**
 BookshopListView (list of nearby bookshops, with the map as the detail).
 */
struct BookshopListView: View {
    
    // 1. STATE VARIABLES
    
    // Locations
    @State private var locations = BookshopLocation.defaults
    @State private var selectedLocationID: BookshopLocation.ID?
    
    // Search
    @State private var locationProvider = LocationProvider()
    private let searchService = BookshopSearch()
    
    // 2. VIEW
    var body: some View {
        
        NavigationSplitView {
            
            VStack(spacing: 0) {
                
                // --- HEADER
                BrandHeader(title: "Bookshops", subtitle: "Near Your Location")
                    // drawn above the list so the shadow is not covered
                    .zIndex(1)
                
                // --- LIST OF BOOKSHOPS
                List(selection: $selectedLocationID) {
                    
                    Section {
                        
                        ForEach(locations) { location in
                            BookshopRow(location: location)
                                .tag(location.id)
                        }
                        
                    } header: {
                        
                        Text("Locations")
                            .foregroundStyle(Color.brandPrimary)
                            // header lines up with the card edges instead of the text inside the rows
                            .listRowInsets(.horizontal, 0)
                            .padding(.bottom, ListLayout.headerToListSpacing)
                    }
                    .headerProminence(.increased)
                    .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
                }
                // VERTICAL: gap above the first section
                .contentMargins(.top, ListLayout.topSpacing, for: .scrollContent)
                // same list style as Wishlist, so the header is the same size
                // (a list inside NavigationSplitView otherwise gets the smaller sidebar style)
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
                .background(Color.brandBackground)
                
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
            }

            // BACKGROUND
            // Also fills behind the header and status bar, since the header has no background in dark mode.
            .background(Color.brandBackground.ignoresSafeArea())
            
        // --- MAP VIEW
        } detail: {
            
            BookshopsMapView(
                locations: locations,
                selectedLocationID: $selectedLocationID
            )
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle("View Map")
            // Don't display the main tab view
            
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

// ADDITIONAL

/**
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
            
            HStack(spacing: 8) {
                
                // --- LOCATION ICON
                Image(systemName: "mappin.and.ellipse")
                
                VStack(alignment: .leading, spacing: 2) {
                    
                    // --- LOCATION NAME
                    Text(location.title)
                        .font(.headline)
                    
                    // --- DISTANCE AWAY
                    Text("INSERT km away")
                        .font(.subheadline)
                        .foregroundStyle(Color.brandSecondaryText)
                        .monospacedDigit()
                }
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
