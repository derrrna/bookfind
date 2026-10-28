//
//  BookshopsMapView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import MapKit
import SwiftUI

/**
 BookshopsMapView (map of bookshop locations).
 */
struct BookshopsMapView: View {
    
    // 1. INPUT
    let locations: [BookshopLocation]
    // Selected location shared with the list
    @Binding var selectedLocationID: BookshopLocation.ID?
    
    // 2. STATE VARIABLES
    
    // Map camera
    @State private var cameraPosition: MapCameraPosition = .automatic
    
    // Selected location on the map
    @State private var mapSelectedLocationID: BookshopLocation.ID?
    
    // Error handling
    @State private var isShowingError = false
    
    // 3. ENVIRONMENT
    // Reduce Motion setting: the card fades instead of sliding when it's on
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    // 4. VIEW
    var body: some View {
        
        Map(position: $cameraPosition, selection: $mapSelectedLocationID) {
            
            // --- BOOKSHOP LOCATIONS
            ForEach(locations) { location in
                
                Marker(
                    location.title,
                    systemImage: "books.vertical.fill",
                    coordinate: location.coordinate
                )
                .tag(location.id)
                .tint(.brown)
            }
            
            // --- CURRENT LOCATION OF USER
            UserAnnotation()
        }
        
        // MAP CONTROLS
        .mapControls {
            MapCompass()
            MapScaleView()
            MapUserLocationButton()
        }
        
        // NOTE: the tab bar cannot be hidden here while Bookshops is a
        // NavigationSplitView, because hiding it on the detail column also
        // hides it on the list column. Revisit if this becomes a NavigationStack.
        
        // ANNOTATION CARD
        .safeAreaInset(edge: .bottom) {
            
            // The ZStack stays in place so the card has somewhere to animate in and out of
            ZStack {
                if let selectedLocation {
                    LocationInfoCard(
                        location: selectedLocation,
                        onOpenInMaps: { openInMaps(selectedLocation) }
                    )
                    // TEXT SIZE CAP: grows up to the first accessibility size, then stops,
                    // so the card stays a card on the map instead of covering it
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    // TODO: measured off the mockup. The system tab bar's width
                    // is not exposed, so this inset is hardcoded.
                    .padding(.horizontal, 54)
                    .padding(.bottom, 8)
                    // A new shop counts as a new card, so switching shops animates too
                    .id(selectedLocation.id)
                    // Slides up from the bottom edge and fades in (fade only with Reduce Motion)
                    .transition(
                        reduceMotion
                            ? .opacity
                            : .move(edge: .bottom).combined(with: .opacity)
                    )
                }
            }
            .animation(.snappy, value: selectedLocation?.id)
        }
        
        // ON-CHANGE OF: selected location
        .onChange(of: mapSelectedLocationID) { _, newSelection in
            guard let newSelection else { return }
            selectedLocationID = newSelection
        }
        .onChange(of: selectedLocationID, initial: true) { _, newSelection in
            mapSelectedLocationID = newSelection
            
            guard let newSelection,
                  let location = locations.first(where: { $0.id == newSelection }) else { return }
            
            focus(on: location)
        }
        .onChange(of: locations) { _, newLocations in
            if newLocations.isEmpty {
                cameraPosition = .automatic
            }
            
            // After a re-search, drop the selection if that shop isn't in the new results
            if let current = selectedLocationID,
               newLocations.contains(where: { $0.id == current }) == false {
                selectedLocationID = nil
                mapSelectedLocationID = nil
            }
        }
        
        // ERROR ALERT
        .alert("Unable to Open Maps", isPresented: $isShowingError) {
            Button("Dismiss", role: .cancel) {}
        } message: {
            Text("Maps could not be opened for this bookshop.")
        }
    }
    
    /**
     SELECTED LOCATION
     The bookshop currently selected on the map, if any.
     */
    private var selectedLocation: BookshopLocation? {
        locations.first { $0.id == mapSelectedLocationID }
    }
    
    /**
     FOCUS
     Repositions the camera on the specified location.
     */
    private func focus(on location: BookshopLocation) {
        cameraPosition = .region(
            MKCoordinateRegion(
                center: location.coordinate,
                // 300m across: close enough to see the surrounding streets
                latitudinalMeters: 300,
                longitudinalMeters: 300
            )
        )
    }
    
    /**
     OPEN IN MAPS
     Opens the selected bookshop in the Maps app with driving directions.
     */
    private func openInMaps(_ location: BookshopLocation) {
        
        let mapItem = MKMapItem(
            location: CLLocation(latitude: location.latitude, longitude: location.longitude),
            address: nil
        )
        mapItem.name = location.title
        
        let opened = mapItem.openInMaps(
            launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving]
        )
        
        if !opened {
            isShowingError = true
        }
    }
}

// ADDITIONAL

/**
 LOCATION INFO CARD
 Card shown for the selected bookshop.
 */
private struct LocationInfoCard: View {
    
    // INPUT
    let location: BookshopLocation
    let onOpenInMaps: () -> Void
    
    // ENVIRONMENT
    // User's current dynamic text size
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    // Dark mode uses the MyBookshelvesView colours (dark maroon card, elevated icon tile)
    @Environment(\.colorScheme) private var colorScheme
    
    // DYNAMIC TYPE
    // Icon tile grows with the preferred text size, never < 44pt minimum touch target.
    @ScaledMetric(relativeTo: .headline) private var iconTile: CGFloat = 44
    
    var body: some View {
    
        let isLarge = dynamicTypeSize.isAccessibilitySize
        
        // Icon beside the text, or above it at accessibility sizes
        let layout = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))
        
        // Name beside the distance, or above it at accessibility sizes
        let textLayout = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        
        return VStack(spacing: 12) {
            
            layout {
                
                // --- LOCATION ICON
                Image(systemName: "mappin.and.ellipse")
                    .font(.headline)
                    .frame(width: min(iconTile, 72), height: min(iconTile, 72))
                    .background(colorScheme == .dark ? Color.brandElevated : Color.brandSurfaceSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                
                // At accessibility text sizes the distance moves below the name;
                // otherwise they share a line. One copy of the content either way.
                textLayout {
                    
                    // --- LOCATION NAME
                    Text(location.title)
                        .font(.headline)
                        //DYNAMIC TYPING
                        // Wrap onto more lines instead of truncating.
                        .fixedSize(horizontal: false, vertical: true)
                    
                    if isLarge == false {
                        Spacer(minLength: 8)
                    }
                    
                    // --- DISTANCE
                    Text("\(location.distanceText) away")
                        .font(.subheadline)
                        .monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            // Inherited by the icon, name and distance (not the button)
            .foregroundStyle(Color.brandOnSurface)
            
            // --- OPEN IN MAPS BUTTON
            Button(action: onOpenInMaps) {
                Text("Open in Maps")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
            }
            .buttonBorderShape(.roundedRectangle(radius: 12))
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .frame(maxWidth: 420, alignment: .leading)
        // Shadow sits on the background shape only, not on the card's content.
        .background(
            RoundedRectangle(cornerRadius: 16)
                // Light: brand red. Dark: dark maroon page colour.
                .fill(colorScheme == .dark ? Color.brandBackground : Color.brandSurface)
                .shadow(radius: 4, y: 2)
        )
    }
}
