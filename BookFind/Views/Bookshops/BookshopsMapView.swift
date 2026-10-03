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
    
    let locations: [BookshopLocation]
    
    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var locationProvider = LocationProvider()
    
    // ROUTE
    @State private var displayedRoute: DisplayedRoute?
    @State private var pendingRouteDestinationID: BookshopLocation.ID?
    @State private var routeErrorMessage = ""
    @State private var isShowingRouteError = false
    
    // SELECTED LOCATIONS
    @Binding var selectedLocationID: BookshopLocation.ID?
    @State private var mapSelectedLocationID: BookshopLocation.ID?
    private var selectedLocation: BookshopLocation? {
        locations.first {$0.id == mapSelectedLocationID}
    }
    
    var body: some View {
        
        Map(position: $cameraPosition, selection:  $mapSelectedLocationID) {
            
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
            
            // DRAW THE ROUTE
            if let displayedRoute {
                MapPolyline(displayedRoute.route.polyline)
                    .stroke(.brown, lineWidth: 6)
            }
            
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
                AnnotationCard(
                    location: selectedLocation,
                    route: displayedRoute?.destinationID == selectedLocation.id
                        ? displayedRoute?.route : nil,
                    isCalculatingRoute: pendingRouteDestinationID == selectedLocation.id,
                    onShowRoute: { beginRoute(to: selectedLocation) },
                    onClearRoute: clearRoute,
                    onOpenInMaps: { openInMaps(selectedLocation) }
                )
                .padding(.horizontal)
                .padding(.bottom, 8)
            }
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
        
        // ON-CHANGE OF: routes
        .onChange(of: locations) { _, newLocations in
            if newLocations.isEmpty {
                cameraPosition = .automatic
            }

            let routeIDs = [displayedRoute?.destinationID, pendingRouteDestinationID]
                .compactMap { $0 }
            if routeIDs.contains(where: { id in
                !newLocations.contains(where: { $0.id == id })
            }) {
                clearRoute()
            }
        }
        .alert("Unable to Calculate Route", isPresented: $isShowingRouteError) {
            Button("Dismiss", role: .cancel) {}
        } message: {
            Text(routeErrorMessage)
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
    
    /**
     Function that begins a route from the user location to the bookshop.
     */
    private func beginRoute(to destination: BookshopLocation) {
        
        pendingRouteDestinationID = destination.id
        locationProvider.requestLocation { result in
            guard pendingRouteDestinationID == destination.id else {return}
            
            switch result {
            case .success(let coordinate):
                calculateRoute(from: coordinate, to: destination)
            case .failure(let error):
                pendingRouteDestinationID = nil
                showRouteError(error.localizedDescription)
            }
        }
        
    }
    
    /**
     Function that calculates the route from source to destination.
     */
    private func calculateRoute(from sourceCoordinate: CLLocationCoordinate2D, to destination: BookshopLocation) {
        let request = MKDirections.Request()
        request.source = MKMapItem(
            location: CLLocation(latitude: sourceCoordinate.latitude, longitude: sourceCoordinate.longitude),
            address: nil
        )
        request.destination = MKMapItem(
            location: CLLocation(latitude: destination.latitude, longitude: destination.longitude),
            address: nil
        )
        request.transportType = .automobile

        Task {
            do {
                let response = try await MKDirections(request: request).calculate()
                guard pendingRouteDestinationID == destination.id else { return }
                guard let calculatedRoute = response.routes.first else {
                    showRouteError("No driving route could be found for this destination.")
                    pendingRouteDestinationID = nil
                    return
                }

                displayedRoute = DisplayedRoute(
                    destinationID: destination.id,
                    route: calculatedRoute
                )
                cameraPosition = .rect(calculatedRoute.polyline.boundingMapRect)
            } catch {
                guard pendingRouteDestinationID == destination.id else { return }
                showRouteError(error.localizedDescription)
            }

            pendingRouteDestinationID = nil
        }
    }
    
    /**
     TODO
     */
    private func clearRoute() {
        displayedRoute = nil
        pendingRouteDestinationID = nil
    }
    
    /**
     Opens the selected bookshop in the Maps app with driving directions
     from the user's current location.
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
            showRouteError("Maps could not be opened for this bookshop.")
        }
    }

    /**
     TODO
     */
    private func showRouteError(_ message: String) {
        routeErrorMessage = message
        isShowingRouteError = true
    }
    
}

/**
 TODO
 */
private struct DisplayedRoute {
    let destinationID: BookshopLocation.ID
    let route: MKRoute
}

/**
 Card that
 */
private struct AnnotationCard: View {
    let location: BookshopLocation
    let route: MKRoute?
    let isCalculatingRoute: Bool
    
    let onShowRoute: () -> Void
    let onClearRoute: () -> Void
    let onOpenInMaps: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(location.title)
                .font(.headline)

            if !location.subtitle.isEmpty {
                Text(location.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Label(location.coordinateText, systemImage: "location")
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()

            if let route {
                HStack(spacing: 16) {
                    Label(distanceText(for: route), systemImage: "road.lanes")
                    Label(travelTimeText(for: route), systemImage: "clock")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)

                Button("Clear Route", systemImage: "xmark", action: onClearRoute)
                    .buttonStyle(.bordered)
            } else {
                Button(action: onShowRoute) {
                    if isCalculatingRoute {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Label("Show Driving Route", systemImage: "car.fill")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isCalculatingRoute)
            }
            
            // OPENING IN MAPS
            Button("Open in Maps",
                   systemImage: "map.fill",
                   action: onOpenInMaps)
            
        }
        .frame(maxWidth: 420, alignment: .leading)
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .shadow(radius: 4, y: 2)
    }

    
    private func distanceText(for route: MKRoute) -> String {
        if route.distance >= 1_000 {
            return String(format: "%.1f km", route.distance / 1_000)
        }

        return "\(Int(route.distance.rounded())) m"
    }

    private func travelTimeText(for route: MKRoute) -> String {
        let minutes = max(1, Int((route.expectedTravelTime / 60).rounded()))
        return "\(minutes) min"
    }
}
