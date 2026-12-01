import Foundation
import SwiftData

@Model
final class dbActivity {

    @Attribute(.unique)
    var id: UUID

    var title: String
    var date: Date
    var cityName: String
    var latitude: Double
    var longitude: Double
    var isOutdoor: Bool
    var notes: String

    init(
        id: UUID = UUID(),
        title: String,
        date: Date,
        cityName: String,
        latitude: Double,
        longitude: Double,
        isOutdoor: Bool,
        notes: String = ""
    ) {
        self.id = id
        self.title = title
        self.date = date
        self.cityName = cityName
        self.latitude = latitude
        self.longitude = longitude
        self.isOutdoor = isOutdoor
        self.notes = notes
    }
}
