import SwiftUI

struct EditReminderSheet: View {
    let reminder: Reminder
    let onSave: (String, String, Date?) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var note: String = ""
    @State private var date: Date = Date()
    @State private var hasDate: Bool = false

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Edit Reminder")
                    .font(.system(.title, design: .serif))
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .padding(.bottom, 18)

                VStack(alignment: .leading, spacing: 14) {
                    field(label: "Title") {
                        TextField("Title", text: $title)
                            .font(.system(size: 16))
                            .padding(12)
                            .background(Color("Background"))
                            .cornerRadius(10)
                    }

                    field(label: "Date") {
                        HStack {
                            Toggle("", isOn: $hasDate)
                                .labelsHidden()
                                .tint(Color("Accent"))
                            if hasDate {
                                DatePicker("", selection: $date, displayedComponents: .date)
                                    .labelsHidden()
                            }
                            Spacer()
                        }
                        .padding(12)
                        .background(Color("Background"))
                        .cornerRadius(10)
                    }

                    field(label: "Note") {
                        TextEditor(text: $note)
                            .font(.system(size: 16))
                            .frame(minHeight: 80)
                            .padding(8)
                            .scrollContentBackground(.hidden)
                            .background(Color("Background"))
                            .cornerRadius(10)
                    }
                }
                .padding(.horizontal, 20)

                Spacer()

                HStack(spacing: 10) {
                    Button("Cancel") { dismiss() }
                        .font(.system(size: 15, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(Color("Background"))
                        .foregroundColor(Color("TextPrimary"))
                        .cornerRadius(12)

                    Button("Save") {
                        let t = title.trimmingCharacters(in: .whitespaces)
                        guard !t.isEmpty else { return }
                        onSave(t, note.trimmingCharacters(in: .whitespaces), hasDate ? date : nil)
                        dismiss()
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .background(Color("TextPrimary"))
                    .foregroundColor(Color("Background"))
                    .cornerRadius(12)
                }
                .padding(20)
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            title = reminder.title
            note = reminder.note
            if let d = reminder.date {
                date = d
                hasDate = true
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func field(label: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Color("TextSecondary"))
            content()
        }
    }
}
