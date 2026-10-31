//
//  LocationProvider.swift
//  BookFind
//
//  Created by Danna Pabayo on 3/10/2026.
//

import CoreLocation

/**
 Possible location errors.
 */
enum LocationError: LocalizedError {
    
    case permissionDenied
    case unavailable
    case timedOut
    
    var errorDescription: String? {
        
        switch self {
        case .permissionDenied:
            "Location access is unavailable. Enable it in Settings to use your current location."
        case .unavailable:
            "Your current location is temporarily unavailable."
        case .timedOut:
            "A current location could not be obtained. Please try again."
        }
    }
}

/**
 LocationProvider (gets the user's current location).
 */
@MainActor
final class LocationProvider: NSObject, CLLocationManagerDelegate {

    // Allows us to pass in a Result and a error returning nothing
    typealias Completion = (Result<CLLocationCoordinate2D, LocationError>) -> Void
    
    // The location manager, the request currently waiting for an answer, and its 15 second timeout.
    private let manager = CLLocationManager()
    private var completion: Completion?
    private var timeoutTask: Task<Void, Never>?
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
    }
    
    /**
     ASYNC REQUEST
     Same request as the lab's requestLocation(completion:), but waits for the
     result instead, so the view can call it with try await.
     */
    func requestLocation() async throws -> CLLocationCoordinate2D {
        try await withCheckedThrowingContinuation { continuation in
            requestLocation(completion: { result in
                continuation.resume(with: result)
            })
        }
    }
    
    /**
     REQUEST LOCATION (COMPLETION)
     Requests location of user.
     */
    func requestLocation(completion: @escaping Completion) {
        
        // A request is already running: the new one takes over, and the old
        // one is ended with an error so whoever was waiting on it doesn't wait forever.
        if let previous = self.completion {
            self.completion = completion
            previous(.failure(.unavailable))
            return
        }
        
        self.completion = completion
        handleAuthorization(manager.authorizationStatus)
    }
    
    /**
     HANDLE AUTHORIZATION
     Asks for permission if it hasn't been asked yet, starts finding the location if allowed, and fails if denied.
     */
    private func handleAuthorization(_ status: CLAuthorizationStatus) {
        switch status {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            startUpdates()
        case .denied, .restricted:
            finish(with: .failure(.permissionDenied))
        @unknown default:
            finish(with: .failure(.unavailable))
        }
    }
    
    /**
     AUTHORIZATION CHANGED
     Called by iOS when the user answers the permission popup, and carries on the waiting request with the new answer.
     */
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard completion != nil else {return}
        handleAuthorization(manager.authorizationStatus)
    }
    
    /**
     START UPDATES
     Starts finding the location and gives up with a timed out error if nothing arrives within 15 seconds.
     */
    private func startUpdates() {
        guard timeoutTask == nil else { return }

        manager.startUpdatingLocation()
        timeoutTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(15))
            guard !Task.isCancelled else { return }
            self?.finish(with: .failure(.timedOut))
        }
    }
    
    /**
     DID UPDATE LOCATIONS
     Called by iOS with new locations, and finishes with the newest one that is accurate and less than 15 seconds old.
     */
    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        guard let location = locations.last(where: {
            $0.horizontalAccuracy >= 0 && abs($0.timestamp.timeIntervalSinceNow) <= 15
        }) else {return}
                
        finish(with: .success(location.coordinate))
    }
    
    /**
     DID FAIL WITH ERROR
     Called by iOS when finding the location fails, and ignores a temporary unknown location but turns a denied one into a permission error.
     */
    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        if let coreLocationError = error as? CLError {
            if coreLocationError.code == .locationUnknown { return }
            if coreLocationError.code == .denied {
                finish(with: .failure(.permissionDenied))
                return
            }
        }
        
        finish(with: .failure(.unavailable))
    }
    
    /**
     FINISH
     Stops finding the location, clears the timeout and the waiting request, then sends the result back once.
     */
    private func finish(with result: Result<CLLocationCoordinate2D, LocationError>) {
        let completion = completion
        self.completion = nil
        manager.stopUpdatingLocation()
        timeoutTask?.cancel()
        timeoutTask = nil
        completion?(result)
    }
}
