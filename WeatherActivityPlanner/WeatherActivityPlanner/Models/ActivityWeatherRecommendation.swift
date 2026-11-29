import Foundation

struct ActivityWeatherRecommendation {

    static func recommendation(
        weatherCode: Int,
        temperature: Double,
        rainChance: Int
    ) -> String {

        if (95...99).contains(weatherCode) {
            return "Thunderstorms expected. Indoor activities are recommended."
        }

        if (71...77).contains(weatherCode) || weatherCode == 85 || weatherCode == 86 {
            return "Snow is expected. Be careful with outdoor activities."
        }

        if rainChance >= 60 || (61...67).contains(weatherCode) || (80...82).contains(weatherCode) {
            return "Rain is likely. Consider planning an indoor activity."
        }

        if temperature >= 95 {
            return "It is very hot outside. Stay hydrated and avoid long outdoor activities."
        }

        if temperature <= 40 {
            return "It is cold outside. Wear warm clothing if going outdoors."
        }

        if weatherCode == 0 || weatherCode == 1 || weatherCode == 2 {
            return "Great weather for outdoor activities!"
        }

        return "Weather conditions look okay. Check the forecast before heading out."
    }

    static func dailyRecommendation(
        weatherCode: Int,
        highTemperature: Double,
        lowTemperature: Double,
        rainChance: Int
    ) -> String {

        let message = recommendation(
            weatherCode: weatherCode,
            temperature: highTemperature,
            rainChance: rainChance
        )

        if lowTemperature <= 40 &&
            rainChance < 60 &&
            !(51...99).contains(weatherCode) {
            return "Temperatures may drop below 40°F. Bring warm clothing for evening activities."
        }

        return message
    }
}
