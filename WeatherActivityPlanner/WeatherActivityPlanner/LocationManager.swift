import Foundation
import CoreLocation
import Combine
import MapKit

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var geocodeRequest: MKReverseGeocodingRequest?

    @Published var location: CLLocation?
    @Published var cityName = "Current Location"
    @Published var errorMessage = ""
    @Published var isLoading = false

    var authorizationStatus: CLAuthorizationStatus {
        manager.authorizationStatus
    }

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    // Request location only when asked.
    func useMyLocation() {
        guard !isLoading else { return }
        errorMessage = ""
        location = nil
        cityName = "Current Location"
        isLoading = true

        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            showPermissionError()
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard isLoading else { return }

        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            showPermissionError()
        default:
            break
        }
    }

    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        guard let currentLocation = locations.last else {
            isLoading = false
            errorMessage = "Location unavailable. Please try again."
            return
        }

        location = currentLocation
        cityName = "Finding city..."
        geocodeRequest = MKReverseGeocodingRequest(location: currentLocation)

        guard let request = geocodeRequest else {
            cityName = "Current Location"
            isLoading = false
            return
        }

        request.getMapItems { [weak self] items, error in
            DispatchQueue.main.async {
                self?.cityName = items?.first?.addressRepresentations?.cityName
                    ?? "Current Location"
                self?.isLoading = false
            }
        }
    }

    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        isLoading = false
        if (error as? CLError)?.code == .denied {
            showPermissionError()
        } else {
            errorMessage = "Couldn't find your location. Please try again."
        }
    }

    private func showPermissionError() {
        isLoading = false
        errorMessage = "Allow location access in Location Permissions to use this feature."
    }
}
