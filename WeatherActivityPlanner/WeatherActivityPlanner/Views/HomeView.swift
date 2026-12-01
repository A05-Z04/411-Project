import Foundation
import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allInvitations: [ActivityInvitation]
    @State private var planToDelete: dbActivity?
    @State private var showDeleteConfirmation = false
    @State private var showDeleteError = false
    @Query(sort: \dbActivity.date) private var allActivities: [dbActivity]
    @AppStorage("weatherPlanner.temperatureUnit") private var temperatureUnit = "F"
    @AppStorage("weatherPlanner.autoRefresh") private var autoRefresh = false

    let cityName: String
    let latitude: Double
    let longitude: Double
    let isLocating: Bool
    let onUseLocation: () -> Void
    let showForecast: () -> Void
    let showSettings: () -> Void

    init(
        cityName: String,
        latitude: Double,
        longitude: Double,
        isLocating: Bool,
        onUseLocation: @escaping () -> Void,
        showForecast: @escaping () -> Void,
        showSettings: @escaping () -> Void
    ) {
        self.cityName = cityName
        self.latitude = latitude
        self.longitude = longitude
        self.isLocating = isLocating
        self.onUseLocation = onUseLocation
        self.showForecast = showForecast
        self.showSettings = showSettings
    }


    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel = ForecastViewModel()
    @State private var lastUpdated: Date?
    @State private var showWeatherCard = false
    @State private var isVisible = false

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

                            HStack(alignment: .center, spacing: 8) {
                                Text(cityName)
                                    .font(.largeTitle)
                                    .bold()
                                    .accessibilityAddTraits(.isHeader)
                                    .layoutPriority(1)

                                Spacer(minLength: 0)

                                Button(action: onUseLocation) {
                                    if isLocating {
                                        ProgressView()
                                    } else {
                                        Label("My Location", systemImage: "location.fill")
                                    }
                                }
                                .font(.caption)
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                                .disabled(isLocating)
                                .accessibilityLabel("Use My Location")
                            }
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
                    // Use the same request pattern as the refresh button.
                    await Task {
                        await loadWeather()
                    }.value
                }
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: showSettings) {
                        Label("Settings", systemImage: "gearshape")
                            .labelStyle(.iconOnly)
                    }
                }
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
            .confirmationDialog("Delete this plan?", isPresented: $showDeleteConfirmation) {
                Button("Delete Plan", role: .destructive) {
                    if let planToDelete {
                        deletePlan(planToDelete)
                    }
                }
            } message: {
                Text("The plan and its invitations will be removed.")
            }
            .alert("Could not delete plan", isPresented: $showDeleteError) {
                Button("OK", role: .cancel) { }
            }
            .task {
                if viewModel.weather == nil {
                    await loadWeather()
                }
            }
            .onAppear { isVisible = true }
            .onDisappear { isVisible = false }
            .task(id: autoRefresh && scenePhase == .active && isVisible) {
                guard autoRefresh, scenePhase == .active, isVisible else { return }
                await refreshAutomatically()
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
                    Text(TemperatureDisplay.text(weather.current.temperature_2m, unit: temperatureUnit))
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
                        value: TemperatureDisplay.text(high, unit: temperatureUnit)
                    )
                }

                if let low = weather.daily.temperature_2m_min.first {
                    LabeledContent(
                        "Today's low",
                        value: TemperatureDisplay.text(low, unit: temperatureUnit)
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

    private var upcomingActivities: [dbActivity] {
        let startOfToday = Calendar.current.startOfDay(for: Date())
        return Array(allActivities.filter { $0.date >= startOfToday }.prefix(3))
    }

    private var activitiesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Upcoming Activities", systemImage: "calendar.badge.clock")
                .font(.title2)
                .bold()
                .accessibilityAddTraits(.isHeader)

            if upcomingActivities.isEmpty {
                Text("No upcoming activities. Add a plan from the Plans tab.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(upcomingActivities) { activity in
                    HStack(spacing: 12) {
                        NavigationLink {
                            ActivityPlanDetailView(activity: activity)
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(activity.title)
                                    .font(.headline)
                                Label(
                                    activity.date.formatted(date: .abbreviated, time: .shortened),
                                    systemImage: "calendar"
                                )
                                Label(activity.cityName, systemImage: "mappin.and.ellipse")
                                Text(activity.isOutdoor ? "Outdoor" : "Indoor")
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .font(.subheadline)
                        }
                        .buttonStyle(.plain)

                        Button(role: .destructive) {
                            planToDelete = activity
                            showDeleteConfirmation = true
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(.red)
                                .padding(10)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Delete \(activity.title)")
                    }

                    if activity.id != upcomingActivities.last?.id {
                        Divider()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private func deletePlan(_ activity: dbActivity) {
        for invitation in allInvitations where invitation.activityID == activity.id {
            modelContext.delete(invitation)
        }
        modelContext.delete(activity)
        do {
            try modelContext.save()
        } catch {
            print("Failed to delete plan: \(error)")
            showDeleteError = true
        }
        planToDelete = nil
    }

    private func loadWeather() async {
        guard !viewModel.isLoading else { return }

        let success = await viewModel.loadWeather(latitude: latitude, longitude: longitude)

        if success {
            lastUpdated = .now
        }
    }

    private func refreshAutomatically() async {
        // Refresh stale weather when returning to Home.
        if let lastUpdated, Date().timeIntervalSince(lastUpdated) >= 300 {
            await loadWeather()
        }

        while !Task.isCancelled {
            do {
                try await Task.sleep(for: .seconds(300))
            } catch {
                return
            }

            guard !Task.isCancelled, autoRefresh,
                  scenePhase == .active, isVisible else { return }

            if lastUpdated.map({ Date().timeIntervalSince($0) >= 300 }) ?? true {
                await loadWeather()
            }
        }
    }
}
