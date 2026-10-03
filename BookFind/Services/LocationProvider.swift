//
//  LocationProvider.swift
//  BookFind
//
//  Created by Danna Pabayo on 3/10/2026.
//

import CoreLocation

@MainActor
final class LocationProvider: NSObject, CLLocationManagerDelegate {
    
    /**
     Location-error handler.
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
    
    //TODO: explain this part
    private let manager = CLLocationManager()
    private var completion: Completion?
    private var timeoutTask: Task<Void, Never>?
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
    }
    
    /**
     Requests location of user.
     */
    func requestLocation(completion: @escaping Completion) {
        
        if self.completion != nil {
            self.completion = completion
            return
        }
        
        self.completion = completion
        handleAuthorization(manager.authorizationStatus)
    }
    
    /**
     TODO
     */
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard completion != nil else {return}
        handleAuthorization(manager.authorizationStatus)
    }
    
    /**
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
     TODO
     */
    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        if let coreLocationErorr = error as? CLError {
            if coreLocationErorr.code == .locationUnknown { return }
            if coreLocationErorr.code == .denied {
                finish(with: .failure(.permissionDenied))
                return
            }
        }
        
        finish(with: .failure(.unavailable))
    }
    
    /**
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
