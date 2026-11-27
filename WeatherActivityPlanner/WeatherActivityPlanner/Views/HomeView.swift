import Foundation
import SwiftUI

struct HomeView: View {
    let cityName: String
    let latitude: Double
    let longitude: Double
    let showForecast: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @StateObject private var viewModel = ForecastViewModel()
    @State private var lastUpdated: Date?
    @State private var showWeatherCard = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Match the background to the current conditions.
                WeatherBackground(
                    weatherCode: viewModel.weather?.current.weather_code
                )

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Your home city")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            Text(cityName)
                                .font(.largeTitle)
                                .bold()
                                .accessibilityAddTraits(.isHeader)
                        }

                        weatherSection

                        Button {
                            showForecast()
                        } label: {
                            HStack {
                                Label(
                                    "View 7-Day Forecast",
                                    systemImage: "calendar"
                                )

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.footnote)
                                    .bold()
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .accessibilityHint("Switches to the Forecast tab.")

                        activitiesSection
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                }
                .refreshable {
                    await loadWeather()
                }
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task {
                            await loadWeather()
                        }
                    } label: {
                        Label("Refresh weather", systemImage: "arrow.clockwise")
                            .labelStyle(.iconOnly)
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .task {
                if viewModel.weather == nil {
                    await loadWeather()
                }
            }
        }
    }

    private var weatherSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let weather = viewModel.weather {
                VStack(alignment: .leading, spacing: 10) {
                    weatherCard(weather)

                    if let lastUpdated {
                        Label(
                            "Updated \(lastUpdated.formatted(date: .omitted, time: .shortened))",
                            systemImage: "clock"
                        )
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    }
                }
                .opacity(reduceMotion || showWeatherCard ? 1 : 0)
                .offset(y: reduceMotion || showWeatherCard ? 0 : 12)
                .task {
                    guard !reduceMotion, !showWeatherCard else { return }

                    // Let the card render before starting the fade.
                    try? await Task.sleep(for: .milliseconds(80))
                    guard !Task.isCancelled else { return }

                    withAnimation(.easeOut(duration: 0.65)) {
                        showWeatherCard = true
                    }
                }
            }

            if let error = viewModel.errorMessage {
                Text(
                    viewModel.weather == nil
                        ? error
                        : "Couldn't refresh. Showing the last weather loaded."
                )
                .foregroundStyle(.secondary)

                Button("Try Again") {
                    Task {
                        await loadWeather()
                    }
                }
                .disabled(viewModel.isLoading)

            } else if viewModel.weather == nil {
                ProgressView("Loading weather...")
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
    }

    private func weatherCard(_ weather: WeatherResponse) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Current conditions")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(Int(weather.current.temperature_2m.rounded()))°F")
                        .font(.system(size: 56, weight: .semibold, design: .rounded))
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)

                    Text(WeatherCondition.description(for: weather.current.weather_code))
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: WeatherCondition.icon(for: weather.current.weather_code))
                    .symbolRenderingMode(.multicolor)
                    .font(.system(size: 48))
                    .accessibilityHidden(true)
            }

            Divider()

            VStack(spacing: 14) {
                if let high = weather.daily.temperature_2m_max.first {
                    LabeledContent(
                        "Today's high",
                        value: "\(Int(high.rounded()))°F"
                    )
                }

                if let low = weather.daily.temperature_2m_min.first {
                    LabeledContent(
                        "Today's low",
                        value: "\(Int(low.rounded()))°F"
                    )
                }

                if let rainChance = weather.daily.precipitation_probability_max.first {
                    LabeledContent(
                        "Rain chance today",
                        value: "\(rainChance)%"
                    )
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        // Material keeps the text readable over the weather colors.
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private var activitiesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Upcoming Activities", systemImage: "calendar.badge.clock")
                .font(.title2)
                .bold()
                .accessibilityAddTraits(.isHeader)

            Text("No activities planned yet. Your saved activities will appear here.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private func loadWeather() async {
        guard !viewModel.isLoading else { return }

        await viewModel.loadWeather(latitude: latitude, longitude: longitude)

        // Only update the time after a successful load.
        if viewModel.weather != nil && viewModel.errorMessage == nil {
            lastUpdated = .now
        }
    }
}
