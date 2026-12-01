import SwiftUI
import Foundation

struct HourlyForecastView: View {
    @AppStorage("weatherPlanner.temperatureUnit") private var temperatureUnit = "F"

    let hourly: HourlyWeather
    let timezone: String?
    let utcOffsetSeconds: Int?

    private var hourCount: Int {
        // Keep every index within the available data.
        let counts = [
            hourly.time.count,
            hourly.temperature_2m.count,
            hourly.weather_code.count,
            hourly.precipitation_probability.count,
            hourly.is_day.count,
            24
        ]

        return counts.min() ?? 0
    }

    private var forecastTimeZone: TimeZone {
        // Match the offset used in the API's local timestamps.
        if let offset = utcOffsetSeconds,
           let zone = TimeZone(secondsFromGMT: offset) {
            return zone
        }

        if let timezone,
           let zone = TimeZone(identifier: timezone) {
            return zone
        }

        return TimeZone(secondsFromGMT: 0)!
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Next 24 Hours", systemImage: "clock")
                .font(.title2)
                .bold()

            if let timezone {
                Text(
                    "Local forecast times · \(timezone.replacingOccurrences(of: "_", with: " "))"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            if hourCount == 0 {
                Text("Hourly forecast unavailable.")
                    .foregroundStyle(.secondary)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(0..<hourCount, id: \.self) { index in
                            hourCard(at: index)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    private func hourCard(at index: Int) -> some View {
        VStack(spacing: 12) {
            VStack(spacing: 4) {
                Text(formatTime(hourly.time[index], as: "h a"))
                    .font(.subheadline)
                    .bold()

                // Show the weekday so midnight is easy to follow.
                Text(formatTime(hourly.time[index], as: "EEE"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Image(systemName: icon(at: index))
                .symbolRenderingMode(.multicolor)
                .font(.title2)
                .frame(height: 32)
                .accessibilityLabel(
                    WeatherCondition.description(
                        for: hourly.weather_code[index] ?? -1
                    )
                )

            if let temperature = hourly.temperature_2m[index] {
                Text(TemperatureDisplay.text(temperature, unit: temperatureUnit))
                    .font(.title3)
                    .bold()
            } else {
                Text("—")
                    .font(.title3)
                    .accessibilityLabel("Temperature unavailable")
            }

            if let chance = hourly.precipitation_probability[index] {
                Label("\(chance)%", systemImage: "drop.fill")
                    .font(.caption)
                    .foregroundStyle(.blue)
                    .accessibilityLabel(
                        "\(chance) percent chance of precipitation"
                    )
            } else {
                Text("No precip. data")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 100)
        .padding(.vertical, 18)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func icon(at index: Int) -> String {
        let code = hourly.weather_code[index] ?? -1

        // Use moon icons for clear or partly cloudy nights.
        if hourly.is_day[index] == 0 {
            if code == 0 {
                return "moon.stars.fill"
            }

            if code == 1 || code == 2 {
                return "cloud.moon.fill"
            }
        }

        return WeatherCondition.icon(for: code)
    }

    private func formatTime(_ value: String, as format: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = forecastTimeZone
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm"

        guard let date = formatter.date(from: value) else {
            return value
        }

        formatter.dateFormat = format
        return formatter.string(from: date)
    }
}
