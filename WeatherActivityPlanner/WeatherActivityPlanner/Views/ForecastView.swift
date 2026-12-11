import SwiftUI

struct ForecastView: View {
    @AppStorage("weatherPlanner.temperatureUnit") private var temperatureUnit = "F"

    @StateObject private var viewModel = ForecastViewModel()

    var cityName: String = "Fullerton"
    var latitude: Double = 33.87
    var longitude: Double = -117.92

    var body: some View {
        NavigationStack {
            ZStack {
                WeatherBackground(
                    weatherCode: viewModel.weather?.current.weather_code
                )

                Group {
                    if viewModel.isLoading {
                        ProgressView("Loading weather...")
                            .frame(
                                maxWidth: .infinity,
                                maxHeight: .infinity
                            )

                    } else if let weather = viewModel.weather {
                        forecastContent(weather)

                    } else if let error = viewModel.errorMessage {
                        VStack(spacing: 16) {
                            Image(systemName: "cloud.slash")
                                .font(.largeTitle)

                            Text("Weather Unavailable")
                                .font(.title2)
                                .bold()

                            Text(error)
                                .multilineTextAlignment(.center)

                            Button("Try Again") {
                                Task {
                                    await loadWeather()
                                }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .padding()

                    } else {
                        VStack(spacing: 12) {
                            Text("Weather Forecast")
                                .font(.title2)

                            Button("Load Weather") {
                                Task {
                                    await loadWeather()
                                }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                }
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
            }
            .navigationTitle("Forecast")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
        }
        .task {
            await loadWeather()
        }
    }

    func forecastContent(_ weather: WeatherResponse) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                VStack(spacing: 12) {
                    Text(cityName)
                        .font(.largeTitle)
                        .bold()

                    Text("Current conditions")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Image(
                        systemName: WeatherCondition.icon(
                            for: weather.current.weather_code
                        )
                    )
                    .symbolRenderingMode(.multicolor)
                    .font(.system(size: 64))
                    .accessibilityHidden(true)

                    Text(TemperatureDisplay.text(weather.current.temperature_2m, unit: temperatureUnit))
                        .font(
                            .system(
                                size: 72,
                                weight: .light,
                                design: .rounded
                            )
                        )
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)

                    Text(
                        WeatherCondition.description(
                            for: weather.current.weather_code
                        )
                    )
                    .font(.title3)
                    .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 24))

                // Reuse hourly data from the same weather request.
                if let hourly = weather.hourly {
                    HourlyForecastView(
                        hourly: hourly,
                        timezone: weather.timezone,
                        utcOffsetSeconds: weather.utc_offset_seconds
                    )
                }

                // Compare daily precipitation chances using the existing forecast.
                PrecipitationChartView(
                    daily: weather.daily,
                    cityName: cityName
                )

                VStack(alignment: .leading, spacing: 6) {
                    Label("7-Day Forecast", systemImage: "calendar")
                        .font(.title2)
                        .bold()

                    Text("Tap a day for details.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 0) {
                    ForEach(weather.daily.time.indices, id: \.self) { index in

                        // Pass this day's weather to the detail screen.
                        NavigationLink {
                            ForecastDayDetailView(
                                cityName: cityName,
                                date: formattedDate(weather.daily.time[index]),
                                forecastDate: forecastDate(weather.daily.time[index]),
                                latitude: latitude,
                                longitude: longitude,
                                weatherCode: weather.daily.weather_code[index],
                                high: weather.daily.temperature_2m_max[index],
                                low: weather.daily.temperature_2m_min[index],
                                rainChance: weather.daily.precipitation_probability_max[index]
                            )
                        } label: {
                            HStack(spacing: 10) {
                                Text(
                                    formattedDate(weather.daily.time[index])
                                )
                                .font(.subheadline)

                                Spacer()

                                Image(
                                    systemName: WeatherCondition.icon(
                                        for: weather.daily.weather_code[index]
                                    )
                                )
                                .symbolRenderingMode(.multicolor)
                                .frame(width: 30)
                                .accessibilityHidden(true)

                                Text(
                                    "\(weather.daily.precipitation_probability_max[index])%"
                                )
                                .foregroundStyle(.blue)
                                .frame(width: 45)

                                Text(
                                    TemperatureDisplay.text(weather.daily.temperature_2m_max[index], unit: temperatureUnit)
                                )
                                .fontWeight(.semibold)

                                Text(
                                    TemperatureDisplay.text(weather.daily.temperature_2m_min[index], unit: temperatureUnit)
                                )
                                .foregroundStyle(.secondary)
                            }
                            // Make the entire row tappable.
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if index < weather.daily.time.count - 1 {
                            Divider()
                        }
                    }
                }
                .padding(.horizontal, 16)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 24))
            }
            .padding()
        }
    }

    func formattedDate(_ dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"

        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "EEE, MMM d"

        guard let date = inputFormatter.date(from: dateString) else {
            return dateString
        }

        return outputFormatter.string(from: date)
    }

    func forecastDate(_ dateString: String) -> Date {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: dateString) ?? Date()
    }

    func loadWeather() async {
        await viewModel.loadWeather(
            latitude: latitude,
            longitude: longitude
        )
    }
}

#Preview {
    ForecastView()
}
