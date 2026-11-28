import SwiftUI
import SwiftData

struct FavoritesView: View {

    let selectedCityID: Int?
    let onSelectCity: (FavoriteCity) -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Query(sort: \FavoriteCity.name)
    private var favoriteCities: [FavoriteCity]

    @State private var cityToRemove: FavoriteCity?
    @State private var showRemoveConfirmation = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Keep the page neutral so each city's colors stand out.
                WeatherBackground(weatherCode: nil)

                Group {
                    if favoriteCities.isEmpty {
                        ContentUnavailableView(
                            "Your Places Start Here",
                            systemImage: "globe.europe.africa.fill",
                            description: Text(
                                "Save cities from Search to keep their weather together here."
                            )
                        )
                        .transition(.opacity)

                    } else {
                        List {
                            Section {
                                ForEach(favoriteCities) { city in
                                    FavoriteCityCard(
                                        city: city,
                                        isSelected: selectedCityID == city.cityID,
                                        onSelect: {
                                            onSelectCity(city)
                                        },
                                        onRemove: {
                                            cityToRemove = city
                                            showRemoveConfirmation = true
                                        }
                                    )
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .listRowInsets(
                                        EdgeInsets(
                                            top: 8,
                                            leading: 16,
                                            bottom: 8,
                                            trailing: 16
                                        )
                                    )
                                }
                                .onDelete(perform: deleteFavorites)

                            } header: {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Your weather, everywhere.")
                                        .font(.title2)
                                        .bold()
                                        .foregroundStyle(.primary)

                                    Text(
                                        favoriteCities.count == 1
                                            ? "1 saved city"
                                            : "\(favoriteCities.count) saved cities"
                                    )
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                }
                                .textCase(nil)
                                .padding(.vertical, 12)
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .transition(.opacity)
                    }
                }
                // Animate saved rows and the empty message.
                .animation(
                    reduceMotion ? nil : .easeInOut(duration: 0.25),
                    value: favoriteCities.map(\.cityID)
                )
            }
            .navigationTitle("Favorites")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .alert(
                "Remove favorite?",
                isPresented: $showRemoveConfirmation
            ) {
                Button("Remove", role: .destructive) {
                    if let city = cityToRemove {
                        modelContext.delete(city)
                        saveChanges()
                    }
                    cityToRemove = nil
                }

                Button("Cancel", role: .cancel) {
                    cityToRemove = nil
                }
            } message: {
                Text("Remove \(cityToRemove?.name ?? "this city") from Favorites?")
            }
        }
    }

    private func deleteFavorites(at offsets: IndexSet) {
        // Collect the cities before changing the saved list.
        let citiesToDelete = offsets.map { favoriteCities[$0] }

        for city in citiesToDelete {
            modelContext.delete(city)
        }

        saveChanges()
    }

    private func saveChanges() {
        do {
            try modelContext.save()
        } catch {
            print("Failed to save favorites: \(error)")
        }
    }
}

#Preview {
    FavoritesView(selectedCityID: nil) { _ in }
        .modelContainer(
            for: FavoriteCity.self,
            inMemory: true
        )
}
