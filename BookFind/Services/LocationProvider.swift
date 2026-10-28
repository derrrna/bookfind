//
//  LocationProvider.swift
//  BookFind
//
//  Created by Danna Pabayo on 3/10/2026.
//

import CoreLocation

/**
 LocationProvider (gets the user's current location).
 */
@MainActor
final class LocationProvider: NSObject, CLLocationManagerDelegate {
    
    // ORDER OF EVENTS
    // 1. View calls requestLocation() (async), which calls requestLocation(completion:)
    // 2. handleAuthorization decides: ask, start, or fail
    // 3. If it asked, locationManagerDidChangeAuthorization runs after the user answers
    // 4. startUpdates turns GPS on with a 15 second timeout
    // 5. didUpdateLocations or didFailWithError reports back
    // 6. finish stops everything and hands the result back
    
    // 1. TYPES
    
    /**
     LOCATION ERROR
     What can go wrong, with a message the user can read.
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
    
    // Allows us to pass in a Result and a error returning nothing
    typealias Completion = (Result<CLLocationCoordinate2D, LocationError>) -> Void
    
    // 2. PROPERTIES
    
    //TODO: explain this part
    private let manager = CLLocationManager()
    private var completion: Completion?
    private var timeoutTask: Task<Void, Never>?
    
    // 3. SETUP
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
    }
    
    // 4. GETTING ONE LOCATION (in the order it runs)
    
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
     TODO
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
     TODO
     */
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard completion != nil else {return}
        handleAuthorization(manager.authorizationStatus)
    }
    
    /**
     START UPDATES
     TODO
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
     TODO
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
     TODO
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
     TODO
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
