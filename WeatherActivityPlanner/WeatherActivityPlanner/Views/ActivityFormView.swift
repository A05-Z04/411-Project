import SwiftUI
import SwiftData

struct ActivityFormView: View {
    @AppStorage("weatherPlanner.temperatureUnit") private var temperatureUnit = "F"
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let activity: dbActivity?

    @State private var title: String
    @State private var selectedDate: Date
    @State private var cityName: String
    @State private var latitude: Double
    @State private var longitude: Double
    @State private var isOutdoor: Bool
    @State private var notes: String

    @State private var citySearch = ""
    @State private var cityResults: [City] = []
    @State private var isSearching = false
    @State private var searchError = ""

    @State private var weather: WeatherResponse?
    @State private var weatherLoading = false
    @State private var weatherError = false
    @State private var saveError = false

    private let weatherService = WeatherService()
    private let cityService = CitySearchService()

    init(
        activity: dbActivity? = nil,
        initialDate: Date = Date(),
        initialCityName: String = "Fullerton",
        initialLatitude: Double = 33.87,
        initialLongitude: Double = -117.92
    ) {
        self.activity = activity
        _title = State(initialValue: activity?.title ?? "")
        _selectedDate = State(initialValue: activity?.date ?? initialDate)
        _cityName = State(initialValue: activity?.cityName ?? initialCityName)
        _latitude = State(initialValue: activity?.latitude ?? initialLatitude)
        _longitude = State(initialValue: activity?.longitude ?? initialLongitude)
        _isOutdoor = State(initialValue: activity?.isOutdoor ?? true)
        _notes = State(initialValue: activity?.notes ?? "")
    }

    private var dayIndex: Int? {
        guard let weather else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: weather.timezone ?? "") ?? .current
        formatter.dateFormat = "yyyy-MM-dd"
        let selectedDay = formatter.string(from: selectedDate)
        return weather.daily.time.firstIndex(of: selectedDay)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Plan Details") {
                    TextField("Activity name", text: $title)
                    DatePicker("Date and time", selection: $selectedDate)
                    Toggle("Outdoor activity", isOn: $isOutdoor)
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }

                Section("Location") {
                    LabeledContent("Selected city", value: cityName)
                    HStack {
                        TextField("Search for a city", text: $citySearch)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .onSubmit { Task { await searchCities() } }
                        Button("Search") {
                            Task { await searchCities() }
                        }
                        .disabled(citySearch.trimmingCharacters(in: .whitespacesAndNewlines).count < 2 || isSearching)
                    }

                    if isSearching { ProgressView("Searching...") }
                    if !searchError.isEmpty {
                        Text(searchError).foregroundStyle(.secondary)
                    }
                    ForEach(cityResults) { city in
                        Button {
                            cityName = city.name
                            latitude = city.latitude
                            longitude = city.longitude
                            cityResults = []
                            citySearch = ""
                            searchError = ""
                        } label: {
                            Text(city.displayName)
                        }
                    }
                }

                Section("Weather for Your Plan") {
                    if weatherLoading {
                        ProgressView("Loading forecast...")
                    } else if let index = dayIndex, let weather,
                              weather.daily.weather_code.indices.contains(index),
                              weather.daily.temperature_2m_max.indices.contains(index),
                              weather.daily.temperature_2m_min.indices.contains(index),
                              weather.daily.precipitation_probability_max.indices.contains(index) {

                        let code = weather.daily.weather_code[index]
                        let high = weather.daily.temperature_2m_max[index]
                        let low = weather.daily.temperature_2m_min[index]
                        let rain = weather.daily.precipitation_probability_max[index]

                        Label(WeatherCondition.description(for: code),
                              systemImage: WeatherCondition.icon(for: code))
                        LabeledContent(
                            "High / Low",
                            value: "\(TemperatureDisplay.text(high, unit: temperatureUnit)) / \(TemperatureDisplay.text(low, unit: temperatureUnit))"
                        )
                        LabeledContent("Rain chance", value: "\(rain)%")

                        Label("Activity Recommendation", systemImage: "lightbulb.fill")
                            .font(.headline)
                        Text(
                            ActivityWeatherRecommendation.dailyRecommendation(
                                weatherCode: code,
                                highTemperature: high,
                                lowTemperature: low,
                                rainChance: rain
                            )
                            .replacingOccurrences(
                                of: "40°F",
                                with: TemperatureDisplay.text(40, unit: temperatureUnit)
                            )
                        )
                        .foregroundStyle(.secondary)
                    } else if weatherError {
                        Text("Weather could not be loaded. You can still save this plan.")
                            .foregroundStyle(.secondary)
                        Button("Retry Weather") {
                            Task { await loadWeather() }
                        }
                    } else {
                        Text("Forecast not available for this date. You can still save your plan.")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(activity == nil ? "Add Plan" : "Edit Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { savePlan() }
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .task(id: "\(latitude),\(longitude)") {
                await loadWeather()
            }
            .alert("Could not save plan", isPresented: $saveError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Please try again.")
            }
        }
    }

    @MainActor
    private func searchCities() async {
        isSearching = true
        searchError = ""
        do {
            cityResults = try await cityService.searchCities(query: citySearch)
            if cityResults.isEmpty { searchError = "No matching cities found." }
        } catch {
            cityResults = []
            searchError = "Could not search cities. Please try again."
        }
        isSearching = false
    }

    @MainActor
    private func loadWeather() async {
        weatherLoading = true
        weather = nil
        weatherError = false
        do {
            weather = try await weatherService.fetchWeather(latitude: latitude, longitude: longitude)
        } catch {
            weatherError = true
        }
        weatherLoading = false
    }

    private func savePlan() {
        let cleanedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTitle.isEmpty else { return }

        if let activity {
            activity.title = cleanedTitle
            activity.date = selectedDate
            activity.cityName = cityName
            activity.latitude = latitude
            activity.longitude = longitude
            activity.isOutdoor = isOutdoor
            activity.notes = notes
        } else {
            modelContext.insert(dbActivity(
                title: cleanedTitle,
                date: selectedDate,
                cityName: cityName,
                latitude: latitude,
                longitude: longitude,
                isOutdoor: isOutdoor,
                notes: notes
            ))
        }

        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save plan: \(error)")
            saveError = true
        }
    }
}
