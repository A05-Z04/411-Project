import SwiftUI
import SwiftData

struct ActivityInvitationsView: View {

    let activityID: UUID
    var activityTitle: String = "Activity"

    @Environment(\.modelContext) private var modelContext
    @Query private var allInvitations: [ActivityInvitation]

    @State private var friendName = ""
    @State private var showSaveError = false

    private var invitations: [ActivityInvitation] {
        allInvitations
            .filter { $0.activityID == activityID }
            .sorted {
                $0.friendName.localizedCaseInsensitiveCompare($1.friendName) == .orderedAscending
            }
    }

    private var goingCount: Int {
        invitations.filter { $0.status == "Going" }.count
    }

    private var pendingCount: Int {
        invitations.filter { $0.status == "Pending" }.count
    }

    private var declinedCount: Int {
        invitations.filter { $0.status == "Declined" }.count
    }

    var body: some View {
        List {

            Section {
                Text(activityTitle)
                    .font(.title2)
                    .bold()

                Text("Manage your friends' responses for this activity.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Section("Invite Friends") {
                HStack {
                    TextField("Friend's name", text: $friendName)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .onSubmit(addFriend)

                    Button("Add") {
                        addFriend()
                    }
                    .disabled(
                        friendName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    )
                }
            }

            Section("Responses") {
                HStack {
                    statusCount("Going", count: goingCount, color: .green)

                    Spacer()

                    statusCount("Pending", count: pendingCount, color: .orange)

                    Spacer()

                    statusCount("Declined", count: declinedCount, color: .red)
                }
                .padding(.vertical, 8)
            }

            Section("Invited Friends") {

                if invitations.isEmpty {
                    Text("No friends invited yet.")
                        .foregroundStyle(.secondary)
                }

                ForEach(invitations) { invitation in
                    VStack(alignment: .leading, spacing: 12) {

                        HStack {
                            Text(invitation.friendName)
                                .font(.headline)

                            Spacer()

                            Button(role: .destructive) {
                                removeFriend(invitation)
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel("Remove \(invitation.friendName)")
                        }

                        Picker(
                            "RSVP for \(invitation.friendName)",
                            selection: Binding(
                                get: { invitation.status },
                                set: { newStatus in
                                    invitation.status = newStatus
                                    saveChanges()
                                }
                            )
                        ) {
                            Text("Pending").tag("Pending")
                            Text("Going").tag("Going")
                            Text("Declined").tag("Declined")
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.vertical, 6)
                }
            }

            Section {
                Text("RSVP responses are managed locally on this device. Friends are not notified automatically.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Invitations")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Unable to save changes", isPresented: $showSaveError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Please try again.")
        }
    }

    private func statusCount(
        _ title: String,
        count: Int,
        color: Color
    ) -> some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(.title2)
                .bold()
                .foregroundStyle(color)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func addFriend() {
        let name = friendName.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !name.isEmpty else {
            return
        }

        let alreadyInvited = invitations.contains {
            $0.friendName.localizedCaseInsensitiveCompare(name) == .orderedSame
        }

        if alreadyInvited {
            friendName = ""
            return
        }

        let invitation = ActivityInvitation(
            activityID: activityID,
            friendName: name
        )

        modelContext.insert(invitation)
        friendName = ""

        saveChanges()
    }

    private func removeFriend(_ invitation: ActivityInvitation) {
        modelContext.delete(invitation)
        saveChanges()
    }

    private func saveChanges() {
        do {
            try modelContext.save()
        } catch {
            print("Failed to save invitation: \(error)")
            showSaveError = true
        }
    }
}

#Preview {
    NavigationStack {
        ActivityInvitationsView(
            activityID: UUID(),
            activityTitle: "Movie Night"
        )
    }
    .modelContainer(for: ActivityInvitation.self, inMemory: true)
}
