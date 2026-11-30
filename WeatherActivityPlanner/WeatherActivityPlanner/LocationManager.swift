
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

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    // Request location permission
    func useMyLocation() {
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else if manager.authorizationStatus == .authorizedWhenInUse ||
                  manager.authorizationStatus == .authorizedAlways {
            manager.requestLocation()
        } else {
            errorMessage = "Location access is disabled."
        }
    }

    // Get location after permission is granted
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse ||
           manager.authorizationStatus == .authorizedAlways {
            manager.requestLocation()
        }
    }

    // Save location and find the city
    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        guard let currentLocation = locations.last else { return }

        location = currentLocation
        errorMessage = ""
        cityName = "Finding city..."

        // Convert coordinates into a city name
        geocodeRequest?.cancel()
        geocodeRequest = MKReverseGeocodingRequest(location: currentLocation)

        geocodeRequest?.getMapItems { [weak self] items, error in
            DispatchQueue.main.async {
                self?.cityName =
                    items?.first?.addressRepresentations?.cityName
                    ?? "Current Location"
            }
        }
    }

    // Handle location errors
    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        errorMessage = error.localizedDescription
    }
}
