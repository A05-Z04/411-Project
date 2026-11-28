import SwiftUI

struct FavoriteCityCard: View {

    let city: FavoriteCity
    let isSelected: Bool

    @StateObject private var viewModel = ForecastViewModel()

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {

            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(city.name)
                        .font(.title2)
                        .bold()

                    if let region = city.admin1, !region.isEmpty {
                        Text("\(region), \(city.country)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else {
                        Text(city.country)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                if let weather = viewModel.weather {
                    Text("\(Int(weather.current.temperature_2m.rounded()))°F")
                        .font(.system(size: 34, weight: .medium, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }

            if let weather = viewModel.weather {
                Label(
                    WeatherCondition.description(
                        for: weather.current.weather_code
                    ),
                    systemImage: WeatherCondition.icon(
                        for: weather.current.weather_code
                    )
                )
                .symbolRenderingMode(.multicolor)
                .font(.subheadline)

            } else if viewModel.isLoading {
                ProgressView("Loading weather...")
                    .font(.subheadline)

            } else if viewModel.errorMessage != nil {
                // The city can still be selected if weather fails.
                Label("Weather unavailable", systemImage: "wifi.exclamationmark")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Divider()

            HStack {
                if isSelected {
                    Label(
                        "Selected forecast",
                        systemImage: "checkmark.circle.fill"
                    )
                    .font(.caption)
                } else {
                    Label("Saved city", systemImage: "star.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Label("Weather options", systemImage: "chevron.right")
                    .font(.caption)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background {
            // Each city gets its own weather colors.
            WeatherBackground(
                weatherCode: viewModel.weather?.current.weather_code
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(.primary.opacity(0.08), lineWidth: 1)
        }
        .task {
            // Load a weather snapshot when the card appears.
            if viewModel.weather == nil {
                await viewModel.loadWeather(
                    latitude: city.latitude,
                    longitude: city.longitude
                )
            }
        }
    }
}
