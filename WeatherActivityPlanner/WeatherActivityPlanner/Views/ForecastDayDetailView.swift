import SwiftUI

struct ForecastDayDetailView: View {
    @AppStorage("weatherPlanner.temperatureUnit") private var temperatureUnit = "F"

    let cityName: String
    let date: String
    let forecastDate: Date
    let latitude: Double
    let longitude: Double
    let weatherCode: Int
    let high: Double
    let low: Double
    let rainChance: Int

    @State private var showAddPlan = false

    var body: some View {
        ZStack {
            WeatherBackground(weatherCode: weatherCode)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(cityName)
                            .font(.largeTitle)
                            .bold()

                        Text(date)
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: 16) {
                        Text("Daily forecast")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Image(systemName: WeatherCondition.icon(for: weatherCode))
                            .symbolRenderingMode(.multicolor)
                            .font(.system(size: 72))
                            .accessibilityHidden(true)

                        Text(WeatherCondition.description(for: weatherCode))
                            .font(.title2)
                            .bold()
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 24))

                    VStack(spacing: 18) {
                        LabeledContent(
                            "High",
                            value: TemperatureDisplay.text(high, unit: temperatureUnit)
                        )

                        Divider()

                        LabeledContent(
                            "Low",
                            value: TemperatureDisplay.text(low, unit: temperatureUnit)
                        )

                        Divider()

                        LabeledContent(
                            "Chance of precipitation",
                            value: "\(rainChance)%"
                        )
                    }
                    .padding(24)
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 24))

                    VStack(alignment: .leading, spacing: 12) {
                        Label("Activity Recommendation", systemImage: "lightbulb.fill")
                            .font(.headline)

                        Text(
                            ActivityWeatherRecommendation.dailyRecommendation(
                                weatherCode: weatherCode,
                                highTemperature: high,
                                lowTemperature: low,
                                rainChance: rainChance
                            )
                            .replacingOccurrences(
                                of: "40°F",
                                with: TemperatureDisplay.text(40, unit: temperatureUnit)
                            )
                        )
                        .font(.body)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 24))

                    Button {
                        showAddPlan = true
                    } label: {
                        Label("Plan an Activity for This Day", systemImage: "calendar.badge.plus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.borderedProminent)

                    Text("Forecast for this day. Conditions may change as the date gets closer.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
        }
        .navigationTitle("Day Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .sheet(isPresented: $showAddPlan) {
            ActivityFormView(
                initialDate: forecastDate,
                initialCityName: cityName,
                initialLatitude: latitude,
                initialLongitude: longitude
            )
        }
    }
}

#Preview {
    NavigationStack {
        ForecastDayDetailView(
            cityName: "Fullerton",
            date: "Wed, Dec 2",
            forecastDate: Date(),
            latitude: 33.87,
            longitude: -117.92,
            weatherCode: 2,
            high: 78,
            low: 56,
            rainChance: 10
        )
    }
}
