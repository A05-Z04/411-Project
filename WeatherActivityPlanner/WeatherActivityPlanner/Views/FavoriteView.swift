import SwiftUI
import SwiftData

struct FavoritesView: View {

    let selectedCityID: Int?
    let onSelectCity: (FavoriteCity) -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Query(sort: \FavoriteCity.name)
    private var favoriteCities: [FavoriteCity]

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
                                    Button {
                                        onSelectCity(city)
                                    } label: {
                                        FavoriteCityCard(
                                            city: city,
                                            isSelected: selectedCityID == city.cityID
                                        )
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityHint(
                                        "Choose whether to view weather or set this as your Home city."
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
                                            ? "1 saved city · Swipe left to remove"
                                            : "\(favoriteCities.count) saved cities · Swipe left to remove"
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
                // Animate saved rows and the empty message when the list changes.
                .animation(
                    reduceMotion ? nil : .easeInOut(duration: 0.25),
                    value: favoriteCities.map(\.cityID)
                )
            }
            .navigationTitle("Favorites")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }

    private func deleteFavorites(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(favoriteCities[index])
        }

        do {
            try modelContext.save()
        } catch {
            print("Failed to delete favorite: \(error)")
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
