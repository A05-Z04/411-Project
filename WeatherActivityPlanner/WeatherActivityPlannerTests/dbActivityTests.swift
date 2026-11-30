import Foundation
import SwiftData
import XCTest

@testable import WeatherActivityPlanner

final class dbActivityTests: XCTestCase {

    @MainActor
    func makeContainer() throws -> ModelContainer {
        let schema = Schema([
            FavoriteCity.self,
            dbActivity.self
        ])

        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true
        )

        return try ModelContainer(
            for: schema,
            configurations: [configuration]
        )
    }

    @MainActor
    func makeActivity() -> dbActivity {
        return dbActivity(
            title: "Hiking",
            date: Date(),
            cityName: "Santa Ana",
            latitude: 33.7455,
            longitude: -117.8677,
            isOutdoor: true,
            notes: "Bring water"
        )
    }

    @MainActor
    func testCreateActivity() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let activity = makeActivity()

        context.insert(activity)
        try context.save()

        let activities = try context.fetch(
            FetchDescriptor<dbActivity>()
        )

        XCTAssertEqual(activities.count, 1)
        XCTAssertEqual(activities.first?.title, "Hiking")
        XCTAssertEqual(activities.first?.cityName, "Santa Ana")
    }

    @MainActor
    func testReadActivity() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let activity = makeActivity()

        context.insert(activity)
        try context.save()

        let activities = try context.fetch(
            FetchDescriptor<dbActivity>()
        )

        XCTAssertEqual(activities.first?.id, activity.id)
        XCTAssertEqual(activities.first?.date, activity.date)
        XCTAssertEqual(activities.first?.latitude, 33.7455)
        XCTAssertEqual(activities.first?.longitude, -117.8677)
        XCTAssertEqual(activities.first?.isOutdoor, true)
        XCTAssertEqual(activities.first?.notes, "Bring water")
    }

    @MainActor
    func testUpdateActivity() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let activity = makeActivity()

        context.insert(activity)
        try context.save()

        activity.title = "Indoor Basketball"
        activity.isOutdoor = false
        activity.notes = "Bring basketball shoes"

        try context.save()

        let activities = try context.fetch(
            FetchDescriptor<dbActivity>()
        )

        XCTAssertEqual(activities.first?.title, "Indoor Basketball")
        XCTAssertEqual(activities.first?.isOutdoor, false)
        XCTAssertEqual(activities.first?.notes, "Bring basketball shoes")
    }

    @MainActor
    func testDeleteActivity() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let activity = makeActivity()

        context.insert(activity)
        try context.save()

        context.delete(activity)
        try context.save()

        let activities = try context.fetch(
            FetchDescriptor<dbActivity>()
        )

        XCTAssertTrue(activities.isEmpty)
    }

    @MainActor
    func testMultipleActivities() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let firstActivity = makeActivity()

        let secondActivity = dbActivity(
            title: "Running",
            date: Date(),
            cityName: "Fullerton",
            latitude: 33.8704,
            longitude: -117.9242,
            isOutdoor: true
        )

        context.insert(firstActivity)
        context.insert(secondActivity)

        try context.save()

        let activities = try context.fetch(
            FetchDescriptor<dbActivity>()
        )

        XCTAssertEqual(activities.count, 2)
        XCTAssertNotEqual(firstActivity.id, secondActivity.id)
    }

    @MainActor
    func testActivityPersistence() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)

        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        defer {
            try? FileManager.default.removeItem(at: directory)
        }

        let schema = Schema([
            FavoriteCity.self,
            dbActivity.self
        ])

        let configuration = ModelConfiguration(
            schema: schema,
            url: directory.appendingPathComponent("Activities.store")
        )

        let activityID = UUID()

        do {
            let container = try ModelContainer(
                for: schema,
                configurations: [configuration]
            )

            let activity = makeActivity()
            activity.id = activityID

            container.mainContext.insert(activity)
            try container.mainContext.save()
        }

        do {
            let container = try ModelContainer(
                for: schema,
                configurations: [configuration]
            )

            let activities = try container.mainContext.fetch(
                FetchDescriptor<dbActivity>()
            )

            XCTAssertEqual(activities.count, 1)
            XCTAssertEqual(activities.first?.id, activityID)
            XCTAssertEqual(activities.first?.title, "Hiking")
            XCTAssertEqual(activities.first?.cityName, "Santa Ana")
        }
    }
}
