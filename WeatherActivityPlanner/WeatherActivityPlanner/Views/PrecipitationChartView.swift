import SwiftUI
import Charts
import Foundation

struct PrecipitationChartView: View {

    let daily: DailyWeather
    let cityName: String

    private struct ForecastDay: Identifiable {
        let id: String
        let label: String
        let fullDate: String
        let chance: Int
        let weatherCode: Int?
    }

    private var days: [ForecastDay] {
        let input = DateFormatter()
        input.locale = Locale(identifier: "en_US_POSIX")
        input.timeZone = TimeZone(secondsFromGMT: 0)
        input.dateFormat = "yyyy-MM-dd"

        let short = DateFormatter()
        short.locale = Locale(identifier: "en_US_POSIX")
        short.timeZone = input.timeZone
        short.dateFormat = "EEE\nd"

        let full = DateFormatter()
        full.locale = Locale(identifier: "en_US_POSIX")
        full.timeZone = input.timeZone
        full.dateFormat = "EEE, MMM d"

        // Use the same index to match the date, chance, and weather icon.
        return daily.time.prefix(7).enumerated().compactMap { index, dateString in
            guard daily.precipitation_probability_max.indices.contains(index),
                  let date = input.date(from: dateString) else {
                return nil
            }

            let chance = daily.precipitation_probability_max[index]
            guard (0...100).contains(chance) else {
                return nil
            }

            let weatherCode = daily.weather_code.indices.contains(index)
                ? daily.weather_code[index]
                : nil

            return ForecastDay(
                id: dateString,
                label: short.string(from: date),
                fullDate: full.string(from: date),
                chance: chance,
                weatherCode: weatherCode
            )
        }
    }

    var body: some View {
        let forecastDays = days
        let lowestChance = forecastDays.map(\.chance).min() ?? 0

        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Label("Weekly Precipitation", systemImage: "chart.bar.fill")
                    .font(.title2)
                    .bold()

                Text(
                    "Each bar shows the highest hourly chance of rain, snow, or other precipitation that day in \(cityName). The icons show the day's forecast."
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
            }

            if forecastDays.isEmpty {
                Text("Precipitation data is unavailable.")
                    .foregroundStyle(.secondary)
            } else {
                Chart(forecastDays) { day in
                    BarMark(
                        x: .value("Day", day.id),
                        y: .value("Precipitation chance", day.chance)
                    )
                    .foregroundStyle(
                        day.chance == lowestChance ? Color.teal : Color.blue
                    )
                    .cornerRadius(5)
                    .annotation(position: .top) {
                        Text("\(day.chance)%")
                            .font(.caption2)
                            .bold()
                            .foregroundStyle(
                                day.chance == lowestChance ? Color.teal : Color.primary
                            )
                    }
                    .accessibilityLabel(day.fullDate)
                    .accessibilityValue(Text(spokenForecast(for: day)))
                }
                .chartXScale(domain: forecastDays.map(\.id))
                // Keep the same scale when users switch cities.
                .chartYScale(domain: 0...100)
                .chartYAxis {
                    AxisMarks(
                        position: .leading,
                        values: [0, 25, 50, 75, 100]
                    ) { value in
                        AxisGridLine()

                        AxisValueLabel {
                            if let chance = value.as(Int.self) {
                                Text("\(chance)%")
                                    .font(.caption2)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks(values: forecastDays.map(\.id)) { value in
                        if let date = value.as(String.self),
                           let day = forecastDays.first(where: { $0.id == date }) {
                            AxisValueLabel {
                                VStack(spacing: 4) {
                                    if let weatherCode = day.weatherCode {
                                        Image(systemName: WeatherCondition.icon(for: weatherCode))
                                            .font(.caption)
                                            .foregroundStyle(.primary)
                                            .accessibilityHidden(true)
                                    }

                                    Text(day.label)
                                        .font(.caption2.weight(.semibold))
                                        .multilineTextAlignment(.center)
                                        .foregroundStyle(.primary)
                                }
                            }
                        }
                    }
                }
                .frame(height: 245)
                .padding(.top, 16)
                .accessibilityLabel(
                    "Daily precipitation chances for \(cityName)"
                )

                Divider()

                Text(summary(for: forecastDays))
                    .font(.subheadline)

                Text("Teal marks the lowest chance. Check the full forecast before making outdoor plans.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private func spokenForecast(for day: ForecastDay) -> String {
        let chance = "Highest hourly precipitation chance: \(day.chance) percent."

        guard let weatherCode = day.weatherCode else {
            return chance
        }

        return "\(WeatherCondition.description(for: weatherCode)). \(chance)"
    }

    private func summary(for days: [ForecastDay]) -> String {
        guard let lowest = days.map(\.chance).min() else {
            return "Precipitation data is unavailable."
        }

        let lowestDays = days.filter { $0.chance == lowest }

        // Show ties instead of choosing one day.
        if days.count > 1 && lowestDays.count == days.count {
            return "All \(days.count) days have the same peak chance: \(lowest)%."
        }

        let dates = lowestDays
            .map(\.fullDate)
            .joined(separator: "; ")

        return "Lowest chance: \(dates) at \(lowest)%."
    }
}
