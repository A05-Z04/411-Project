import SwiftUI
import Foundation

struct FavoriteCityCard: View {
    @AppStorage("weatherPlanner.temperatureUnit") private var temperatureUnit = "F"

    let city: FavoriteCity
    let isSelected: Bool
    let onSelect: () -> Void
    let onRemove: () -> Void

    @StateObject private var viewModel = ForecastViewModel()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            // Keep selection separate from the Remove button.
            Button(action: onSelect) {
                VStack(alignment: .leading, spacing: 16) {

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
                            Text(TemperatureDisplay.text(weather.current.temperature_2m, unit: temperatureUnit))
                                .font(.system(
                                    size: 34,
                                    weight: .medium,
                                    design: .rounded
                                ))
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

                        if let identifier = weather.timezone,
                           let timeZone = TimeZone(identifier: identifier) {

                            // Update the clock without fetching weather again.
                            TimelineView(.periodic(from: .now, by: 60)) { context in
                                VStack(alignment: .leading, spacing: 4) {
                                    Label(
                                        localTime(context.date, in: timeZone),
                                        systemImage: "clock"
                                    )
                                    .font(.subheadline)

                                    Text(
                                        timeZone.identifier
                                            .replacingOccurrences(of: "_", with: " ")
                                    )
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }
                            }
                        } else {
                            Text("Local time unavailable")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                    } else if viewModel.isLoading {
                        ProgressView("Loading weather...")
                            .font(.subheadline)

                    } else if viewModel.errorMessage != nil {
                        // Selection still works if the weather request fails.
                        Label(
                            "Weather unavailable",
                            systemImage: "wifi.exclamationmark"
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }

                    Label("Weather options", systemImage: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(
                "Choose whether to view weather or set this as your Home city."
            )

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

                Button(role: .destructive, action: onRemove) {
                    Label("Remove", systemImage: "trash")
                        .font(.subheadline)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Remove \(city.name) from favorites")
            }
        }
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
            // Load a snapshot when the card appears.
            if viewModel.weather == nil {
                await viewModel.loadWeather(
                    latitude: city.latitude,
                    longitude: city.longitude
                )
            }
        }
    }

    private func localTime(_ date: Date, in timeZone: TimeZone) -> String {
        let formatter = DateFormatter()
        formatter.timeZone = timeZone
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
