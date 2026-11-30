
import SwiftUI
import SwiftData
import Foundation
import CoreLocation

struct ContentView: View {

    private enum Tab: Hashable {
        case home
        case forecast
        case search
        case favorites
    }

    private static let homeCityKey = "weatherPlanner.homeCity"

    @State private var selectedTab: Tab = .home

    @State private var homeCity: City?
    @State private var forecastCity: City?

    @State private var pendingCity: City?
    @State private var showCityOptions = false

    // Location detection
    @StateObject private var locationManager = LocationManager()
    @State private var useCurrentLocation = false

    private var cityName: String {
        homeCity?.name ?? "Fullerton"
    }

    private var latitude: Double {
        homeCity?.latitude ?? 33.87
    }

    private var longitude: Double {
        homeCity?.longitude ?? -117.92
    }

    // Forecast location
    private var forecastName: String {
        if useCurrentLocation {
            return locationManager.cityName
        }
        return forecastCity?.name ?? "Fullerton"
    }
    
    private var forecastLatitude: Double {
        if useCurrentLocation, let location = locationManager.location {
            return location.coordinate.latitude
        }
        return forecastCity?.latitude ?? 33.87
    }

    private var forecastLongitude: Double {
        if useCurrentLocation, let location = locationManager.location {
            return location.coordinate.longitude
        }
        return forecastCity?.longitude ?? -117.92
    }

    init() {
        let savedCity = Self.loadHomeCity()
        _homeCity = State(initialValue: savedCity)
        _forecastCity = State(initialValue: savedCity)
    }

    var body: some View {
        TabView(selection: $selectedTab) {

            // Home
            HomeView(
                cityName: cityName,
                latitude: latitude,
                longitude: longitude
            ) {
                forecastCity = homeCity
                useCurrentLocation = false
                selectedTab = .forecast
            }
            .id("home-\(homeCity?.id ?? 0)")
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(Tab.home)

            // Forecast
            ForecastView(
                cityName: forecastName,
                latitude: forecastLatitude,
                longitude: forecastLongitude
            )
            .id(
                useCurrentLocation
                ? "location-\(forecastLatitude)-\(forecastLongitude)"
                : "forecast-\(forecastCity?.id ?? 0)"
            )
            .tabItem {
                Label("Forecast", systemImage: "cloud.sun.fill")
            }
            .tag(Tab.forecast)

            // City Search
            CitySearchView(
                selectedCityID: forecastCity?.id,
                onSelectCity: selectCity
            )
            .tabItem {
                Label("Search", systemImage: "magnifyingglass")
            }
            .tag(Tab.search)

            // Favorite Cities
            FavoritesView(selectedCityID: forecastCity?.id) { favorite in
                selectCity(City(
                    id: favorite.cityID,
                    name: favorite.name,
                    latitude: favorite.latitude,
                    longitude: favorite.longitude,
                    country: favorite.country,
                    admin1: favorite.admin1
                ))
            }
            .tabItem {
                Label("Favorites", systemImage: "star.fill")
            }
            .tag(Tab.favorites)
        }

        // Show the location button on weather screens
        .safeAreaInset(edge: .top, spacing: 0) {
            if selectedTab == .home || selectedTab == .forecast {
                VStack(spacing: 5) {

                    Button {
                        locationManager.useMyLocation()
                    } label: {
                        Label("Use My Location", systemImage: "location.fill")
                    }
                    .buttonStyle(.borderedProminent)

                    if !locationManager.errorMessage.isEmpty {
                        Text(locationManager.errorMessage)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(10)
                .background(.ultraThinMaterial)
            }
        }

        // Update the forecast after location is found
        .onReceive(locationManager.$location) { location in
            guard location != nil else { return }

            useCurrentLocation = true
            selectedTab = .forecast
        }

        .confirmationDialog(
            "Use \(pendingCity?.name ?? "this city")?",
            isPresented: $showCityOptions,
            titleVisibility: .visible
        ) {
            if let city = pendingCity {

                Button("View Weather Only") {
                    forecastCity = city
                    useCurrentLocation = false
                    selectedTab = .forecast
                }

                Button("Set as Home City") {
                    setHomeCity(city)
                }
            }

            Button("Cancel", role: .cancel) {
                pendingCity = nil
            }
        } message: {
            Text("View this city's forecast or use it for your Home screen.")
        }
    }

    private func selectCity(_ city: City) {
        pendingCity = city
        showCityOptions = true
    }

    private func setHomeCity(_ city: City) {
        homeCity = city
        forecastCity = city
        useCurrentLocation = false
        selectedTab = .home

        // Save the selected Home city
        do {
            let data = try JSONEncoder().encode(city)
            UserDefaults.standard.set(data, forKey: Self.homeCityKey)
        } catch {
            print("Failed to save Home city: \(error)")
        }
    }

    private static func loadHomeCity() -> City? {
        guard let data = UserDefaults.standard.data(forKey: homeCityKey) else {
            return nil
        }

        do {
            return try JSONDecoder().decode(City.self, from: data)
        } catch {
            print("Failed to load Home city: \(error)")
            return nil
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(
            for: FavoriteCity.self,
            inMemory: true
        )
}
