import Foundation
import SwiftData

@Model
final class ActivityInvitation {

    @Attribute(.unique)
    var id: UUID

    var activityID: UUID
    var friendName: String
    var status: String

    init(
        activityID: UUID,
        friendName: String,
        status: String = "Pending"
    ) {
        self.id = UUID()
        self.activityID = activityID
        self.friendName = friendName
        self.status = status
    }

    func accept() {
        status = "Going"
    }

    func decline() {
        status = "Declined"
    }

    func reset() {
        status = "Pending"
    }
}
