import SwiftUI
import SwiftData

struct FavoritesView: View {

    let selectedCityID: Int?
    let onSelectCity: (FavoriteCity) -> Void

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \FavoriteCity.name)
    private var favoriteCities: [FavoriteCity]

    var body: some View {
        NavigationStack {
            Group {
                if favoriteCities.isEmpty {
                    ContentUnavailableView(
                        "No Favorite Cities",
                        systemImage: "star",
                        description: Text(
                            "Search for a city and tap the star to save it here."
                        )
                    )
                } else {
                    List {
                        ForEach(favoriteCities) { city in
                            Button {
                                onSelectCity(city)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(city.name)
                                            .font(.headline)

                                        Text(city.country)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }

                                    Spacer()

                                    if selectedCityID == city.cityID {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(Color.accentColor)
                                            .accessibilityLabel("Selected city")
                                    }
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete(perform: deleteFavorites)
                    }
                }
            }
            .navigationTitle("Favorites")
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
