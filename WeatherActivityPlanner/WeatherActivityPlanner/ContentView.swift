import SwiftUI
import SwiftData
import Foundation

struct ContentView: View {

    private enum Tab: Hashable {
        case home
        case forecast
        case search
        case favorites
    }

    private static let homeCityKey = "weatherPlanner.homeCity"

    @State private var selectedTab: Tab = .home

    // Browsing another city shouldn't change Home.
    @State private var homeCity: City?
    @State private var forecastCity: City?

    // Wait for the user's choice before changing cities.
    @State private var pendingCity: City?
    @State private var showCityOptions = false

    private var cityName: String { homeCity?.name ?? "Fullerton" }
    private var latitude: Double { homeCity?.latitude ?? 33.87 }
    private var longitude: Double { homeCity?.longitude ?? -117.92 }

    init() {
        // Restore Home before either weather screen loads.
        let savedCity = Self.loadHomeCity()
        _homeCity = State(initialValue: savedCity)
        _forecastCity = State(initialValue: savedCity)
    }

    var body: some View {
        TabView(selection: $selectedTab) {

            // Home - Teammate's updated HomeView
            HomeView(
                cityName: cityName,
                latitude: latitude,
                longitude: longitude
            ) {
                // This shortcut always shows the Home city's forecast.
                forecastCity = homeCity
                selectedTab = .forecast
            }
            .id("home-\(homeCity?.id ?? 0)")
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(Tab.home)

            // Forecast
            ForecastView(
                cityName: forecastCity?.name ?? "Fullerton",
                latitude: forecastCity?.latitude ?? 33.87,
                longitude: forecastCity?.longitude ?? -117.92
            )
            // Reload weather when the forecast city changes.
            .id("forecast-\(forecastCity?.id ?? 0)")
            .tabItem {
                Label("Forecast", systemImage: "cloud.sun.fill")
            }
            .tag(Tab.forecast)

            // City Search - Adrian
            CitySearchView(
                selectedCityID: forecastCity?.id,
                onSelectCity: selectCity
            )
            .tabItem {
                Label("Search", systemImage: "magnifyingglass")
            }
            .tag(Tab.search)

            // Favorite Cities - Adrian
            FavoritesView(selectedCityID: forecastCity?.id) { favorite in
                // Use the saved city's details for the same selection flow.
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
        .confirmationDialog(
            "Use \(pendingCity?.name ?? "this city")?",
            isPresented: $showCityOptions,
            titleVisibility: .visible
        ) {
            if let city = pendingCity {
                Button("View Weather Only") {
                    forecastCity = city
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
        selectedTab = .home

        // Only save cities chosen as Home.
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
            // Fall back to Fullerton if the saved city can't be read.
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
