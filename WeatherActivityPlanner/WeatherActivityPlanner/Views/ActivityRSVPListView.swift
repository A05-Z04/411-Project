import SwiftUI
import SwiftData

struct ActivityRSVPListView: View {
    var initialCityName: String = "Fullerton"
    var initialLatitude: Double = 33.87
    var initialLongitude: Double = -117.92

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \dbActivity.date) private var activities: [dbActivity]
    @Query private var allInvitations: [ActivityInvitation]

    @State private var showAddPlan = false
    @State private var planToDelete: dbActivity?
    @State private var showDeleteConfirmation = false
    @State private var showSaveError = false

    var body: some View {
        NavigationStack {
            List {
                if activities.isEmpty {
                    ContentUnavailableView(
                        "No Activities Yet",
                        systemImage: "calendar.badge.plus",
                        description: Text("Tap Add Plan to schedule an activity and see the weather forecast.")
                    )
                    Button {
                        showAddPlan = true
                    } label: {
                        Label("Add Plan", systemImage: "plus.circle.fill")
                    }
                } else {
                    Section("Your Activities") {
                        ForEach(activities) { activity in
                            NavigationLink {
                                ActivityPlanDetailView(activity: activity)
                            } label: {
                                VStack(alignment: .leading, spacing: 7) {
                                    Text(activity.title).font(.headline)
                                    Label(activity.date.formatted(date: .abbreviated, time: .shortened), systemImage: "calendar")
                                    Label(activity.cityName, systemImage: "mappin.and.ellipse")
                                    Text(activity.isOutdoor ? "Outdoor" : "Indoor")
                                }
                                .font(.subheadline)
                                .padding(.vertical, 5)
                            }
                            .swipeActions {
                                Button("Delete", role: .destructive) {
                                    planToDelete = activity
                                    showDeleteConfirmation = true
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Plans")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddPlan = true
                    } label: {
                        Label("Add Plan", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddPlan) {
                ActivityFormView(
                    initialCityName: initialCityName,
                    initialLatitude: initialLatitude,
                    initialLongitude: initialLongitude
                )
            }
            .confirmationDialog("Delete this plan?", isPresented: $showDeleteConfirmation) {
                Button("Delete Plan", role: .destructive) {
                    if let planToDelete { deletePlan(planToDelete) }
                }
            } message: {
                Text("The plan and its invitations will be removed.")
            }
            .alert("Could not delete plan", isPresented: $showSaveError) {
                Button("OK", role: .cancel) { }
            }
        }
    }

    private func deletePlan(_ activity: dbActivity) {
        for invitation in allInvitations where invitation.activityID == activity.id {
            modelContext.delete(invitation)
        }
        modelContext.delete(activity)
        do {
            try modelContext.save()
        } catch {
            print("Failed to delete plan: \(error)")
            showSaveError = true
        }
    }
}

struct ActivityPlanDetailView: View {
    let activity: dbActivity
    @State private var showEdit = false

    var body: some View {
        List {
            Section("Activity") {
                LabeledContent("Name", value: activity.title)
                LabeledContent("When", value: activity.date.formatted(date: .abbreviated, time: .shortened))
                LabeledContent("City", value: activity.cityName)
                LabeledContent("Type", value: activity.isOutdoor ? "Outdoor" : "Indoor")
                if !activity.notes.isEmpty {
                    Text(activity.notes)
                }
            }
            Section("Friends") {
                NavigationLink {
                    ActivityInvitationsView(
                        activityID: activity.id,
                        activityTitle: activity.title
                    )
                } label: {
                    Label("Manage Invitations and RSVPs", systemImage: "person.2")
                }
            }
        }
        .navigationTitle("Plan Details")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showEdit = true }
            }
        }
        .sheet(isPresented: $showEdit) {
            ActivityFormView(activity: activity)
        }
    }
}
