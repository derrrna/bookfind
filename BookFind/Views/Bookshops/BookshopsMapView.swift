//
//  BookshopsView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//
//
//  BookshopsMapView.swift
//  BookFind
//

import SwiftUI
import MapKit

struct BookshopsMapView: View {

    let locations: [BookshopLocation]

    @State private var cameraPosition: MapCameraPosition = .automatic

    // SELECTED LOCATIONS
    @Binding var selectedLocationID: BookshopLocation.ID?
    @State private var mapSelectedLocationID: BookshopLocation.ID?

    // ERRORS
    @State private var errorMessage = ""
    @State private var isShowingError = false

    private var selectedLocation: BookshopLocation? {
        locations.first { $0.id == mapSelectedLocationID }
    }

    var body: some View {

        Map(position: $cameraPosition, selection: $mapSelectedLocationID) {

            // BOOKSHOP LOCATIONS
            ForEach(locations) { location in

                Marker(
                    location.title,
                    systemImage: "books.vertical.fill",
                    coordinate: location.coordinate
                )
                .tint(.brown)
                .tag(location.id)
            }

            // CURRENT LOCATION OF USER
            UserAnnotation()
        }

        // MAP CONTROLS
        .mapControls {
            MapCompass()
            MapScaleView()
            MapUserLocationButton()
        }

        // ANNOTATION CARD
        .safeAreaInset(edge: .bottom) {
            if let selectedLocation {
                LocationInfoCard(
                    location: selectedLocation,
                    onOpenInMaps: { openInMaps(selectedLocation) }
                )
                .padding(.horizontal)
                .padding(.bottom, 8)
            }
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
        }
        .alert("Unable to Open Maps", isPresented: $isShowingError) {
            Button("Dismiss", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    /**
     Repositions the camera on the specified location.
     */
    private func focus(on location: BookshopLocation) {
        cameraPosition = .region(
            MKCoordinateRegion(
                center: location.coordinate,
                latitudinalMeters: 1_000,
                longitudinalMeters: 1_000
            )
        )
    }

    /**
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
            errorMessage = "Maps could not be opened for this bookshop."
            isShowingError = true
        }
    }
}

/**
 Card shown for the selected bookshop.
 */
private struct LocationInfoCard: View {

    let location: BookshopLocation
    let onOpenInMaps: () -> Void

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            // LOCATION NAME
            Text(location.title)
                .font(.headline)

            if !location.subtitle.isEmpty {
                Text(location.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            // TODO: distance needed
            Text("INSERT km away")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            // OPEN IN MAPS BUTTON
            Button("Open in Maps", systemImage: "map.fill", action: onOpenInMaps)
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
        }
        .background(Color.white, in:  RoundedRectangle(cornerRadius: 16))
        .frame(maxWidth: 420, alignment: .leading)
        .padding()
        .shadow(radius: 4, y: 2)
    }
}
