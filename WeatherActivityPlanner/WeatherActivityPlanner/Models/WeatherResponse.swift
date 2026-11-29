//
//  WeatherRespone.swift
//  WeatherActivityPlanner
//
//  Created by Julian wang on 10/31/26.
//

import Foundation

struct WeatherResponse: Codable {
    let latitude: Double
    let longitude: Double

    // Used for local clocks and forecast times.
    let timezone: String?
    let utc_offset_seconds: Int?

    let current: CurrentWeather
    let daily: DailyWeather

    // Older responses without hourly data can still decode.
    let hourly: HourlyWeather?
}

struct CurrentWeather: Codable {
    let temperature_2m: Double
    let weather_code: Int
}

struct DailyWeather: Codable {
    let time: [String]
    let weather_code: [Int]
    let temperature_2m_max: [Double]
    let temperature_2m_min: [Double]
    let precipitation_probability_max: [Int]
}

struct HourlyWeather: Codable {
    let time: [String]

    // Individual hours may have missing values.
    let temperature_2m: [Double?]
    let weather_code: [Int?]
    let precipitation_probability: [Int?]
    let is_day: [Int?]
}
