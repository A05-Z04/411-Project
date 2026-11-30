import XCTest
@testable import WeatherActivityPlanner

final class ActivityWeatherRecommendationTests: XCTestCase {

    func testClearWeather() {
        let result = ActivityWeatherRecommendation.recommendation(
            weatherCode: 0,
            temperature: 75,
            rainChance: 10
        )

        XCTAssertEqual(result, "Great weather for outdoor activities!")
    }

    func testRainyWeather() {
        let result = ActivityWeatherRecommendation.recommendation(
            weatherCode: 61,
            temperature: 65,
            rainChance: 80
        )

        XCTAssertEqual(result, "Rain is likely. Consider planning an indoor activity.")
    }

    func testSnowyWeather() {
        let result = ActivityWeatherRecommendation.recommendation(
            weatherCode: 71,
            temperature: 30,
            rainChance: 20
        )

        XCTAssertEqual(result, "Snow is expected. Be careful with outdoor activities.")
    }

    func testThunderstorm() {
        let result = ActivityWeatherRecommendation.recommendation(
            weatherCode: 95,
            temperature: 70,
            rainChance: 90
        )

        XCTAssertEqual(result, "Thunderstorms expected. Indoor activities are recommended.")
    }

    func testHotWeather() {
        let result = ActivityWeatherRecommendation.recommendation(
            weatherCode: 0,
            temperature: 100,
            rainChance: 5
        )

        XCTAssertEqual(result, "It is very hot outside. Stay hydrated and avoid long outdoor activities.")
    }

    func testColdWeather() {
        let result = ActivityWeatherRecommendation.recommendation(
            weatherCode: 0,
            temperature: 35,
            rainChance: 5
        )

        XCTAssertEqual(result, "It is cold outside. Wear warm clothing if going outdoors.")
    }

    func testRainyForecastDay() {
        let result = ActivityWeatherRecommendation.dailyRecommendation(
            weatherCode: 80,
            highTemperature: 64,
            lowTemperature: 58,
            rainChance: 100
        )

        XCTAssertEqual(result, "Rain is likely. Consider planning an indoor activity.")
    }

    func testColdForecastNight() {
        let result = ActivityWeatherRecommendation.dailyRecommendation(
            weatherCode: 2,
            highTemperature: 65,
            lowTemperature: 35,
            rainChance: 10
        )

        XCTAssertEqual(result, "Temperatures may drop below 40°F. Bring warm clothing for evening activities.")
    }
}

