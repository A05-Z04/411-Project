import SwiftUI

struct ForecastDayDetailView: View {

    let cityName: String
    let date: String
    let weatherCode: Int
    let high: Double
    let low: Double
    let rainChance: Int

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                VStack(alignment: .leading, spacing: 8) {
                    Text(cityName)
                        .font(.title)
                        .bold()

                    Text(date)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                // Show the condition for the selected day.
                VStack(spacing: 12) {
                    Image(systemName: WeatherCondition.icon(for: weatherCode))
                        .font(.system(size: 60))
                        .foregroundStyle(.orange)
                        .accessibilityHidden(true)

                    Text(WeatherCondition.description(for: weatherCode))
                        .font(.title2)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical)

                VStack(spacing: 16) {
                    LabeledContent(
                        "High",
                        value: "\(Int(high.rounded()))°F"
                    )

                    Divider()

                    LabeledContent(
                        "Low",
                        value: "\(Int(low.rounded()))°F"
                    )

                    Divider()

                    LabeledContent(
                        "Chance of precipitation",
                        value: "\(rainChance)%"
                    )
                }
                .padding()
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // This is the daily forecast, not current conditions.
                Text("Forecast for this day. Conditions may change as the date gets closer.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Day Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ForecastDayDetailView(
            cityName: "Fullerton",
            date: "Fri, Nov 27",
            weatherCode: 2,
            high: 78,
            low: 56,
            rainChance: 10
        )
    }
}
