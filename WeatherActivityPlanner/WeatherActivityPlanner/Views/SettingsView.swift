import SwiftUI
import CoreLocation
import UIKit

struct SettingsView: View {
    let homeCityName: String
    @ObservedObject var locationManager: LocationManager
    let onViewLocation: () -> Void
    let onSetHome: (City) -> Void
    let onSearchCity: () -> Void

    @AppStorage("weatherPlanner.appearance") private var appearance = "system"
    @AppStorage("weatherPlanner.temperatureUnit") private var temperatureUnit = "F"
    @AppStorage("weatherPlanner.weatherBackgrounds") private var weatherBackgrounds = true
    @AppStorage("weatherPlanner.autoRefresh") private var autoRefresh = false
    @Environment(\.openURL) private var openURL
    @State private var showLocationPermissions = false

    private var permissionDescription: String {
        switch locationManager.authorizationStatus {
        case .authorizedWhenInUse:
            return "Location access is allowed while using the app."
        case .authorizedAlways:
            return "Location access is allowed."
        case .notDetermined:
            return "Location access has not been requested yet."
        case .denied:
            return "Location access is denied. Enable it in iPhone Settings."
        case .restricted:
            return "Location access is restricted by the device."
        @unknown default:
            return "Location permission status is unavailable."
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker(selection: $appearance) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    } label: {
                        Label("Appearance", systemImage: "moon.circle")
                    }

                    Toggle(isOn: $weatherBackgrounds) {
                        Label("Weather backgrounds", systemImage: "paintpalette")
                    }
                }

                Section("Weather") {
                    Picker("Temperature unit", selection: $temperatureUnit) {
                        Text("Fahrenheit (°F)").tag("F")
                        Text("Celsius (°C)").tag("C")
                    }
                    .pickerStyle(.segmented)

                    Toggle(isOn: $autoRefresh) {
                        Label("Auto Refresh", systemImage: "arrow.clockwise")
                    }
                    Text("Refreshes Home weather every 5 minutes while Home is open.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Location") {
                    LabeledContent("Home city", value: homeCityName)

                    Button(action: onSearchCity) {
                        Label("Choose Home City", systemImage: "magnifyingglass")
                    }

                    Button {
                        locationManager.useMyLocation()
                    } label: {
                        Label("Use My Location", systemImage: "location.fill")
                    }
                    .disabled(locationManager.isLoading)

                    if locationManager.isLoading {
                        ProgressView("Finding your location...")
                    } else if let location = locationManager.location {
                        LabeledContent("Detected location", value: locationManager.cityName)

                        Button(action: onViewLocation) {
                            Label("View Local Forecast", systemImage: "cloud.sun")
                        }

                        Button {
                            let city = City(
                                id: -1,
                                name: locationManager.cityName,
                                latitude: location.coordinate.latitude,
                                longitude: location.coordinate.longitude,
                                country: "",
                                admin1: nil
                            )
                            onSetHome(city)
                        } label: {
                            Label("Set as Home City", systemImage: "house.fill")
                        }
                    }

                    if !locationManager.errorMessage.isEmpty {
                        Text(locationManager.errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }

                    Button {
                        showLocationPermissions = true
                    } label: {
                        Label("Location Permissions", systemImage: "lock.shield")
                    }
                }

                Section("Preferences") {
                    Button("Reset Appearance and Units", role: .destructive) {
                        appearance = "system"
                        temperatureUnit = "F"
                        weatherBackgrounds = true
                    }
                }

                Section("About") {
                    LabeledContent("App", value: "Weather Activity Planner")
                    LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                }
            }
            .navigationTitle("Settings")
            .alert("Location Permissions", isPresented: $showLocationPermissions) {
                if locationManager.authorizationStatus == .notDetermined {
                    Button("Request Access") {
                        locationManager.useMyLocation()
                    }
                } else if locationManager.authorizationStatus != .restricted {
                    Button("Open iPhone Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    }
                }
                Button("Done", role: .cancel) { }
            } message: {
                Text(permissionDescription + " If needed, find this app under Settings > Apps, or Privacy & Security > Location Services.")
            }
        }
    }
}
