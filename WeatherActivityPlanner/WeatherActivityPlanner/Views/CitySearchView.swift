import SwiftUI
import SwiftData

struct CitySearchView: View {

    let selectedCityID: Int?
    let onSelectCity: (City) -> Void

    @StateObject private var viewModel = CitySearchViewModel()

    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Query private var favoriteCities: [FavoriteCity]

    @State private var submittedQuery = ""
    @State private var searchInProgress = false

    private struct SuggestedCity: Identifiable {
        let name: String
        let country: String
        let flag: String

        var id: String { name }
    }

    // These are search shortcuts, not preset weather results.
    private let suggestedCities = [
        SuggestedCity(name: "Fullerton", country: "United States", flag: "🇺🇸"),
        SuggestedCity(name: "Tokyo", country: "Japan", flag: "🇯🇵"),
        SuggestedCity(name: "Manila", country: "Philippines", flag: "🇵🇭"),
        SuggestedCity(name: "London", country: "United Kingdom", flag: "🇬🇧"),
        SuggestedCity(name: "Berlin", country: "Germany", flag: "🇩🇪"),
        SuggestedCity(name: "Paris", country: "France", flag: "🇫🇷")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                WeatherBackground(weatherCode: nil)

                Group {
                    if submittedQuery.isEmpty {
                        exploreContent

                    } else if searchInProgress {
                        ProgressView("Searching for \(submittedQuery)...")
                            .padding()
                            .transition(.opacity)

                    } else if let error = viewModel.errorMessage {
                        VStack(spacing: 16) {
                            ContentUnavailableView(
                                "Search Failed",
                                systemImage: "wifi.exclamationmark",
                                description: Text(error)
                            )

                            Button("Try Again") {
                                search(for: submittedQuery)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .padding()
                        .transition(.opacity)

                    } else if viewModel.cities.isEmpty {
                        ContentUnavailableView(
                            "No Cities Found",
                            systemImage: "mappin.slash",
                            description: Text(
                                "No matches for “\(submittedQuery)”. Try another spelling or a nearby city."
                            )
                        )
                        .transition(.opacity)

                    } else {
                        searchResults
                            .transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(
                    reduceMotion ? nil : .easeInOut(duration: 0.25),
                    value: searchInProgress
                )
            }
            .navigationTitle("City Search")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .searchable(
                text: $viewModel.searchText,
                prompt: "Where do you want to check?"
            )
            .onSubmit(of: .search) {
                search(for: viewModel.searchText)
            }
            .onChange(of: viewModel.searchText) { _, newValue in
                // Return to Explore when the search field is cleared.
                if newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    submittedQuery = ""
                }
            }
        }
    }

    private var exploreContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                VStack(alignment: .leading, spacing: 12) {
                    Image(systemName: "globe.americas.fill")
                        .font(.system(size: 42))
                        .foregroundStyle(.blue)
                        .accessibilityHidden(true)

                    Text("Where to next?")
                        .font(.largeTitle)
                        .bold()

                    Text("Check the forecast somewhere new, or find a place you already know.")
                        .foregroundStyle(.secondary)
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 24))

                VStack(alignment: .leading, spacing: 6) {
                    Label("Explore cities", systemImage: "map")
                        .font(.title2)
                        .bold()

                    Text("Tap a city to search for matching locations.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                LazyVGrid(
                    columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ],
                    spacing: 14
                ) {
                    ForEach(suggestedCities) { city in
                        Button {
                            search(for: city.name)
                        } label: {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(city.flag)
                                    .font(.largeTitle)
                                    .accessibilityHidden(true)

                                Text(city.name)
                                    .font(.headline)

                                Text(city.country)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                                Label("Search", systemImage: "arrow.up.right")
                                    .font(.caption)
                                    .foregroundStyle(.blue)
                            }
                            .frame(
                                maxWidth: .infinity,
                                maxHeight: .infinity,
                                alignment: .topLeading
                            )
                            .padding(18)
                            .background(.regularMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(searchInProgress)
                        .accessibilityLabel("Search for \(city.name)")
                    }
                }

                Label {
                    Text("City names can have several matches. Check the region and country before choosing.")
                } icon: {
                    Image(systemName: "info.circle")
                }
                .font(.footnote)
                .foregroundStyle(.secondary)

                Text("For your own search, enter at least two letters and press Search.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
    }

    private var searchResults: some View {
        List {
            Section {
                ForEach(viewModel.cities) { city in
                    HStack(spacing: 12) {
                        Button {
                            onSelectCity(city)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "mappin.and.ellipse")
                                    .font(.title3)
                                    .foregroundStyle(.blue)
                                    .frame(width: 40, height: 40)
                                    .background(
                                        .blue.opacity(0.1),
                                        in: RoundedRectangle(cornerRadius: 12)
                                    )
                                    .accessibilityHidden(true)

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
                            .frame(maxWidth: .infinity, alignment: .leading)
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
                            .frame(minWidth: 44, minHeight: 44)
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
                    .padding(16)
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(
                        EdgeInsets(
                            top: 6,
                            leading: 16,
                            bottom: 6,
                            trailing: 16
                        )
                    )
                }
            } header: {
                Text("\(viewModel.cities.count) results for “\(submittedQuery)”")
                    .textCase(nil)
                    .font(.subheadline)
                    .padding(.vertical, 8)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private func search(for query: String) {
        guard !searchInProgress else { return }

        let trimmedQuery = query.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard trimmedQuery.count >= 2 else { return }

        viewModel.searchText = trimmedQuery
        submittedQuery = trimmedQuery
        searchInProgress = true

        // Typed searches and suggested cities use the same API call.
        Task {
            await viewModel.searchCities()
            searchInProgress = false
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
