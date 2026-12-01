import Foundation

struct TemperatureDisplay {
    static func text(_ fahrenheit: Double, unit: String) -> String {
        let value = unit == "C" ? (fahrenheit - 32) * 5 / 9 : fahrenheit
        return "\(Int(value.rounded()))°\(unit == "C" ? "C" : "F")"
    }
}
