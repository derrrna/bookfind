//
//  BookshopsView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftUI
import MapKit

/**
 BookshopsMapView.
 */
struct BookshopsMapView: View {
    
    @State private var cameraPosition: MapCameraPosition = .automatic
    
    
    let locations: [BookshopLocation]
    
    // SELECTED LOCATIONS
    @Binding var selectedLocationID: BookshopLocation.ID?
    @State private var mapSelectedLocationID: BookshopLocation.ID?
    private var selectedLocation: BookshopLocation? {
        locations.first {$0.id == mapSelectedLocationID}
    }
    
    var body: some View {
        
        Map(position: $cameraPosition, selection:  $mapSelectedLocationID) {
            
        }
        
        // MAP CONTROLS
        .mapControls {
            MapCompass()
            MapScaleView()
        }
        
        // ON-CHANGE OF: selected location
        .onChange(of: mapSelectedLocationID) {_, newSelection in
            guard let newSelection else { return }
            selectedLocationID = newSelection
        }
        .onChange(of: selectedLocationID, initial: true) {_, newSelection in
            mapSelectedLocationID = newSelection
            
            guard let newSelection,
                  let location = locations.first(where: { $0.id == newSelection }) else { return }
            
            focus(on: location)
        }
        
    }
    
    /**
     Function that repositions the camera on the specified location
     at a specific distance away.
     */
    private func focus(on location: BookshopLocation) {
        cameraPosition = .region (
            MKCoordinateRegion(
                center: location.coordinate,
                latitudinalMeters: 1_000,
                longitudinalMeters: 1_000
            )
        )
    }
    
}
