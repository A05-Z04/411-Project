//
//  ForecastViewModel.swift
//  WeatherActivityPlanner
//
//  Created by Julian wang on 10/31/26.
//

import Foundation
import Combine

@MainActor
class ForecastViewModel: ObservableObject {

    @Published var weather: WeatherResponse?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let weatherService = WeatherService()

    @discardableResult
    func loadWeather(latitude: Double, longitude: Double) async -> Bool {
        guard !isLoading, !Task.isCancelled else { return false }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let result = try await weatherService.fetchWeather(
                latitude: latitude,
                longitude: longitude
            )
            try Task.checkCancellation()
            weather = result
            return true
        } catch is CancellationError {
            return false
        } catch let error as URLError where error.code == .cancelled {
            return false
        } catch {
            guard !Task.isCancelled else { return false }
            print("Weather refresh failed: \(error)")
            errorMessage = "Could not load weather data. Please try again."
            return false
        }
    }
}
