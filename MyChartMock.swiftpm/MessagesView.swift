import SwiftUI

struct MessagesView: View {
    @EnvironmentObject private var session: Session
    @State private var readThreadIDs: Set<UUID> = []
    @State private var showCompose = false

    var body: some View {
        NavigationStack {
            List(session.content.messageThreads.sorted { $0.date > $1.date }) { thread in
                NavigationLink {
                    MessageThreadView(thread: thread)
                        .onAppear { markRead(thread) }
                } label: {
                    MessageRow(thread: thread, isRead: readThreadIDs.contains(thread.id))
                }
            }
            .listStyle(.insetGrouped)
            .background(Theme.background)
            .navigationTitle("Messages")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCompose = true
                    } label: {
                        Label("New Message", systemImage: "square.and.pencil")
                    }
                }
            }
            .sheet(isPresented: $showCompose) {
                ComposeMessageView()
            }
        }
    }

    private func markRead(_ thread: MessageThread) {
        guard thread.isUnread, !readThreadIDs.contains(thread.id) else { return }
        readThreadIDs.insert(thread.id)
        session.unreadMessageCount = max(session.unreadMessageCount - 1, 0)
    }
}

struct MessageRow: View {
    let thread: MessageThread
    let isRead: Bool

    private var showsUnreadDot: Bool { thread.isUnread && !isRead }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(showsUnreadDot ? Theme.primary : .clear)
                .frame(width: 9, height: 9)
                .padding(.top, 6)

            InitialsAvatar(name: thread.senderName, size: 40)

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(thread.senderName)
                        .font(.subheadline.weight(showsUnreadDot ? .bold : .medium))
                        .lineLimit(1)
                    Spacer()
                    Text(thread.date.shortStyle)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Text(thread.subject)
                    .font(.footnote.weight(showsUnreadDot ? .semibold : .regular))
                    .lineLimit(1)
                Text(thread.messages.last?.text ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

struct MessageThreadView: View {
    let thread: MessageThread
    @State private var draft = ""

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(thread.messages) { message in
                        bubble(for: message)
                    }
                }
                .padding()
            }

            Divider()
            HStack(spacing: 10) {
                TextField("Type a message…", text: $draft, axis: .vertical)
                    .lineLimit(1...4)
                    .padding(10)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 18))
                Button {
                    draft = ""
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 30))
                }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(Theme.background)
        .navigationTitle(thread.subject)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func bubble(for message: ChatMessage) -> some View {
        VStack(alignment: message.fromPatient ? .trailing : .leading, spacing: 4) {
            if !message.fromPatient {
                HStack(spacing: 8) {
                    InitialsAvatar(name: thread.senderName, size: 24)
                    Text(thread.senderName)
                        .font(.caption.weight(.semibold))
                    Text("· \(thread.senderRole)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Text(message.text)
                .font(.subheadline)
                .padding(12)
                .background(
                    message.fromPatient ? Theme.primary : Theme.card,
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                )
                .foregroundStyle(message.fromPatient ? .white : .primary)
            Text(message.date.formatted(.dateTime.month(.abbreviated).day().hour().minute()))
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, alignment: message.fromPatient ? .trailing : .leading)
    }
}

struct ComposeMessageView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var recipient = "Dr. Anita Rao, MD — Family Medicine"
    @State private var subject = ""
    @State private var messageBody = ""

    private let recipients = [
        "Dr. Anita Rao, MD — Family Medicine",
        "Dr. Marcus Webb, DO — Dermatology",
        "Lakeview Clinic Nursing — Care Team"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("To") {
                    Picker("Recipient", selection: $recipient) {
                        ForEach(recipients, id: \.self) { Text($0) }
                    }
                    .pickerStyle(.navigationLink)
                }
                Section("Subject") {
                    TextField("Subject", text: $subject)
                }
                Section("Message") {
                    TextEditor(text: $messageBody)
                        .frame(minHeight: 140)
                }
                Section {
                    Text("Do not use messaging for urgent issues. If this is an emergency, call 911.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("New Message")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") { dismiss() }
                        .disabled(subject.isEmpty || messageBody.isEmpty)
                }
            }
        }
    }
}
