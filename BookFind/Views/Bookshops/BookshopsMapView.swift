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

        // Sub-page, so the tab bar is dropped (UI proposal, Navigation & Layout)
        .toolbar(.hidden, for: .tabBar)

        // ANNOTATION CARD
        .safeAreaInset(edge: .bottom) {
            if let selectedLocation {
                LocationInfoCard(
                    location: selectedLocation,
                    onOpenInMaps: { openInMaps(selectedLocation) }
                )
                // TODO: measured off the mockup. The system tab bar's width
                // is not exposed, so this inset is hardcoded.
                .padding(.horizontal, 54)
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

    // DYNAMIC TYPE
    // Icon tile grows with the preferred text size, never < 44pt minimum touch target.
    //DYNAMIC TYPING
    @ScaledMetric(relativeTo: .headline) private var iconTile: CGFloat = 44
    // User's current dynamic text size
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {

        //DYNAMIC TYPING
        // Icon moves above the text at accessibility sizes rather than taking
        // width the shop name needs.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))

        return VStack(spacing: 12) {

            layout {

                // LOCATION ICON
                Image(systemName: "mappin.and.ellipse")
                    .font(.headline)
                    .foregroundStyle(Color.brandOnSurface)
                    //DYNAMIC TYPING
                    // Grows with the text, but capped so it cannot swallow the card.
                    .frame(width: min(iconTile, 72), height: min(iconTile, 72))
                    .background(Color.brandSurfaceSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 2) {

                    // DYNAMIC TYPE: At accessibility text sizes the distance moves below the name instead of competing with it for one line.
                    if dynamicTypeSize.isAccessibilitySize {

                        // LOCATION NAME
                        Text(location.title)
                            .font(.headline)
                            .foregroundStyle(Color.brandOnSurface)
                            //DYNAMIC TYPING
                            // Wrap onto more lines instead of truncating.
                            .fixedSize(horizontal: false, vertical: true)

                        // TODO: distance needed
                        Text("INSERT km")
                            .font(.subheadline)
                            .foregroundStyle(Color.brandOnSurface)
                            .monospacedDigit()
                            //DYNAMIC TYPING
                            .fixedSize(horizontal: false, vertical: true)

                    } else {

                        HStack(alignment: .firstTextBaseline, spacing: 8) {

                            // LOCATION NAME
                            Text(location.title)
                                .font(.headline)
                                .foregroundStyle(Color.brandOnSurface)

                            Spacer(minLength: 8)

                            // TODO: distance needed
                            Text("INSERT km")
                                .font(.subheadline)
                                .foregroundStyle(Color.brandOnSurface)
                                .monospacedDigit()
                        }
                    }

                    // TODO: real address needed, placeholder until then
                    Text(location.subtitle.isEmpty
                         ? "Lorem ipsum dolor sit amet, Melbourne"
                         : location.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(Color.brandOnSurface.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            // OPEN IN MAPS BUTTON
            Button(action: onOpenInMaps) {
                Text("Open in Maps")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.roundedRectangle(radius: 12))
        }
        .padding(16)
        .frame(maxWidth: 420, alignment: .leading)
        // Shadow sits on the background shape only, not on the card's content.
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.brandSurface)
                .shadow(radius: 4, y: 2)
        )
    }
}
