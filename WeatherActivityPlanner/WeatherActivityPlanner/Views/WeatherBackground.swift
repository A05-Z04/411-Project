import SwiftUI

struct WeatherBackground: View {

    let weatherCode: Int?
    @AppStorage("weatherPlanner.weatherBackgrounds") private var weatherBackgrounds = true

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var colors: [Color] {
        let darkMode = colorScheme == .dark

        // Use a neutral background before weather loads.
        guard let weatherCode else {
            return darkMode
                ? [Color(red: 0.10, green: 0.14, blue: 0.22), .black]
                : [Color(red: 0.88, green: 0.94, blue: 1.0), .white]
        }

        switch weatherCode {
        case 0, 1, 2:
            return darkMode
                ? [
                    Color(red: 0.08, green: 0.20, blue: 0.38),
                    Color(red: 0.24, green: 0.19, blue: 0.14)
                ]
                : [
                    Color(red: 0.64, green: 0.83, blue: 1.0),
                    Color(red: 1.0, green: 0.92, blue: 0.75)
                ]

        case 3, 45, 48:
            return darkMode
                ? [
                    Color(red: 0.18, green: 0.23, blue: 0.30),
                    Color(red: 0.08, green: 0.11, blue: 0.17)
                ]
                : [
                    Color(red: 0.73, green: 0.81, blue: 0.87),
                    Color(red: 0.93, green: 0.95, blue: 0.97)
                ]

        case 51...67, 80...82:
            return darkMode
                ? [
                    Color(red: 0.10, green: 0.22, blue: 0.34),
                    Color(red: 0.05, green: 0.09, blue: 0.17)
                ]
                : [
                    Color(red: 0.61, green: 0.76, blue: 0.88),
                    Color(red: 0.84, green: 0.90, blue: 0.96)
                ]

        case 71...77, 85, 86:
            return darkMode
                ? [
                    Color(red: 0.19, green: 0.29, blue: 0.38),
                    Color(red: 0.08, green: 0.14, blue: 0.22)
                ]
                : [
                    Color(red: 0.77, green: 0.89, blue: 0.97),
                    .white
                ]

        case 95...99:
            return darkMode
                ? [
                    Color(red: 0.23, green: 0.18, blue: 0.33),
                    Color(red: 0.08, green: 0.08, blue: 0.15)
                ]
                : [
                    Color(red: 0.75, green: 0.73, blue: 0.86),
                    Color(red: 0.90, green: 0.91, blue: 0.96)
                ]

        default:
            return darkMode
                ? [.black, Color(red: 0.15, green: 0.20, blue: 0.28)]
                : [Color(red: 0.88, green: 0.94, blue: 1.0), .white]
        }
    }

    var body: some View {
        LinearGradient(
            colors: weatherBackgrounds ? colors : (colorScheme == .dark ? [.black, .black] : [.white, .white]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
        .animation(
            reduceMotion ? nil : .easeInOut(duration: 0.6),
            value: weatherCode
        )
        .accessibilityHidden(true)
    }
}
