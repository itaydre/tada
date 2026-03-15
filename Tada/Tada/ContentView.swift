import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: ReminderStore

    @State private var newTitle = ""
    @State private var newNote = ""
    @State private var newDate = Date()
    @State private var hasNewDate = false
    @State private var showExtras = false
    @State private var expandedId: String?
    @State private var editingReminder: Reminder?
    @FocusState private var titleFocused: Bool

    var body: some View {
        ZStack {
            Color("Background").ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack(alignment: .firstTextBaseline) {
                    Text("Tada")
                        .font(.system(size: 34, design: .serif))

                    Spacer()

                    HStack(spacing: 6) {
                        ForEach(Filter.allCases, id: \.self) { f in
                            Button(f.rawValue) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    store.filter = f
                                }
                            }
                            .font(.system(size: 13, weight: .medium))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(store.filter == f ? Color("TextPrimary") : Color.clear)
                            .foregroundColor(store.filter == f ? Color("Background") : Color("TextSecondary"))
                            .clipShape(Capsule())
                            .overlay(
                                Capsule().stroke(store.filter == f ? Color.clear : Color("Border"), lineWidth: 1)
                            )
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 20)

                // List
                ScrollView {
                    if store.filtered.isEmpty {
                        emptyState
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(store.filtered) { reminder in
                                ReminderCardView(
                                    reminder: reminder,
                                    isExpanded: expandedId == reminder.id,
                                    onToggleDone: {
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            store.toggleDone(reminder.id)
                                        }
                                    },
                                    onTap: {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            expandedId = expandedId == reminder.id ? nil : reminder.id
                                        }
                                    },
                                    onEdit: { editingReminder = reminder },
                                    onDelete: {
                                        withAnimation(.easeOut(duration: 0.3)) {
                                            store.delete(reminder.id)
                                        }
                                    }
                                )
                                .transition(.asymmetric(
                                    insertion: .move(edge: .top).combined(with: .opacity),
                                    removal: .move(edge: .trailing).combined(with: .opacity)
                                ))
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .safeAreaInset(edge: .bottom) { addBar }
        .sheet(item: $editingReminder) { reminder in
            EditReminderSheet(reminder: reminder) { title, note, date in
                store.update(id: reminder.id, title: title, note: note, date: date)
            }
        }
    }

    // MARK: - Add Bar

    private var addBar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                TextField("New reminder\u{2026}", text: $newTitle)
                    .font(.system(size: 16))
                    .padding(12)
                    .background(Color("Background"))
                    .cornerRadius(10)
                    .focused($titleFocused)
                    .submitLabel(.done)
                    .onSubmit { addReminder() }
                    .onChange(of: titleFocused) { focused in
                        withAnimation(.easeOut(duration: 0.2)) {
                            showExtras = focused
                        }
                    }

                Button(action: addReminder) {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color("Background"))
                        .frame(width: 42, height: 42)
                        .background(Color("TextPrimary"))
                        .clipShape(Circle())
                }
            }

            if showExtras {
                HStack(spacing: 10) {
                    HStack {
                        Toggle("", isOn: $hasNewDate)
                            .labelsHidden()
                            .tint(Color("Accent"))
                        if hasNewDate {
                            DatePicker("", selection: $newDate, displayedComponents: .date)
                                .labelsHidden()
                        } else {
                            Text("Date")
                                .font(.system(size: 14))
                                .foregroundColor(Color("TextSecondary"))
                        }
                    }

                    TextField("Note (optional)", text: $newNote)
                        .font(.system(size: 14))
                        .padding(8)
                        .background(Color("Background"))
                        .cornerRadius(10)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .padding(16)
        .background(Color("CardBackground"))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color("Border")),
            alignment: .top
        )
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Text(store.filter == .open ? "\u{1F389}" : "\u{1F4DD}")
                .font(.system(size: 40))
            Text(emptyMessage)
                .font(.system(size: 15))
                .foregroundColor(Color("TextSecondary"))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    private var emptyMessage: String {
        switch store.filter {
        case .all: return "No reminders yet"
        case .open: return "All done!"
        case .done: return "Nothing completed yet"
        }
    }

    // MARK: - Actions

    private func addReminder() {
        let t = newTitle.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return }
        withAnimation(.easeOut(duration: 0.3)) {
            store.add(title: t, note: newNote.trimmingCharacters(in: .whitespaces), date: hasNewDate ? newDate : nil)
        }
        newTitle = ""
        newNote = ""
        newDate = Date()
        hasNewDate = false
        titleFocused = false
        showExtras = false
    }
}
