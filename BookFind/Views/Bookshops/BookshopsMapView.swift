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
    
    let locations: [BookshopLocation]
    
    // Selected location shared with BookshopsListView (popup)
    @Binding var selectedLocationID: BookshopLocation.ID?
    
    // Selected location on the actual map
    @State private var mapSelectedLocationID: BookshopLocation.ID?
    
    // Map camera
    @State private var cameraPosition: MapCameraPosition = .automatic
    
    // Alert
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @State private var isShowingAlert: Bool = false
    
    // Reduce Motion setting: the card fades instead of sliding when it's on
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    private static let focusSpan: CLLocationDistance = 150
    
    var body: some View {
        
        Map(position: $cameraPosition, selection: $mapSelectedLocationID) {
            
            // --- BOOKSHOP LOCATIONS MARKER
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
        
        
        // LOCATION INFO CARD
        .safeAreaInset(edge: .bottom) {
            
            ZStack {
                if let selectedLocation {
                    LocationInfoCard(
                        location: selectedLocation,
                        onOpenInMaps: { openInMaps(selectedLocation) }
                    )
                    // SIZE CAP: grows up to the first accessibility size. otherwise covers entire map
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    // Measured off the mockup. The system tab bar's width is not exposed, so this inset is hardcoded.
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
        .alert(alertTitle, isPresented: $isShowingAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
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
                latitudinalMeters: Self.focusSpan,
                longitudinalMeters: Self.focusSpan
            )
        )
    }
    
    /**
     OPEN IN MAPS
     Opens the selected bookshop in the Maps app with driving directions.
     */
    private func openInMaps(_ location: BookshopLocation) {
        
        let opened = location.mapItem.openInMaps(
            launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving]
        )
        
        if !opened {
            alertTitle = "Unable to Open Maps"
            alertMessage = "Maps could not be opened for this bookshop."
            isShowingAlert = true
        }
    }
}
