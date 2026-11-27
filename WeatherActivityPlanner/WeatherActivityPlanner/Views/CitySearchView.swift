import SwiftUI
import SwiftData

struct CitySearchView: View {

    let selectedCityID: Int?
    let onSelectCity: (City) -> Void

    @StateObject private var viewModel = CitySearchViewModel()

    @Environment(\.modelContext) private var modelContext

    // Follow the user's motion preference.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Query private var favoriteCities: [FavoriteCity]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {

                if viewModel.isLoading {
                    ProgressView("Searching cities...")
                        .padding()
                        .transition(.opacity)

                } else if let error = viewModel.errorMessage {
                    ContentUnavailableView(
                        "Search Failed",
                        systemImage: "wifi.exclamationmark",
                        description: Text(error)
                    )
                    .transition(.opacity)

                } else if viewModel.cities.isEmpty {
                    ContentUnavailableView(
                        "Find a City",
                        systemImage: "magnifyingglass",
                        description: Text("Search for a city to view its weather.")
                    )
                    .transition(.opacity)

                } else {
                    List(viewModel.cities) { city in
                        HStack(spacing: 12) {

                            Button {
                                onSelectCity(city)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(city.name)
                                            .font(.headline)

                                        Text(city.displayName)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }

                                    Spacer()

                                    if selectedCityID == city.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(Color.accentColor)
                                            .accessibilityLabel("Selected city")
                                    }
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            Button {
                                toggleFavorite(city)
                            } label: {
                                Image(
                                    systemName: isFavorite(city)
                                        ? "star.fill"
                                        : "star"
                                )
                                .foregroundStyle(.yellow)
                                .font(.title3)
                                // Bounce when the saved state changes.
                                .symbolEffect(.bounce, value: isFavorite(city))
                                .symbolEffectsRemoved(reduceMotion)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel(
                                isFavorite(city)
                                    ? "Remove \(city.name) from favorites"
                                    : "Add \(city.name) to favorites"
                            )
                        }
                    }
                    .transition(.opacity)
                }
            }
            // Fade between loading and the search result.
            .animation(
                reduceMotion ? nil : .easeInOut(duration: 0.25),
                value: viewModel.isLoading
            )
            .navigationTitle("City Search")
            .searchable(
                text: $viewModel.searchText,
                prompt: "Search cities"
            )
            .onSubmit(of: .search) {
                Task {
                    await viewModel.searchCities()
                }
            }
        }
    }

    // Check whether a city is already saved.
    private func isFavorite(_ city: City) -> Bool {
        favoriteCities.contains { favorite in
            favorite.cityID == city.id
        }
    }

    // Add or remove a city from SwiftData.
    private func toggleFavorite(_ city: City) {

        if let existingFavorite = favoriteCities.first(where: {
            $0.cityID == city.id
        }) {
            modelContext.delete(existingFavorite)

        } else {
            let newFavorite = FavoriteCity(city: city)
            modelContext.insert(newFavorite)
        }

        do {
            try modelContext.save()
        } catch {
            print("Failed to save favorite city: \(error)")
        }
    }
}

#Preview {
    CitySearchView(selectedCityID: nil) { _ in }
        .modelContainer(
            for: FavoriteCity.self,
            inMemory: true
        )
}
