import SwiftUI

struct ReminderCardView: View {
    let reminder: Reminder
    let isExpanded: Bool
    let onToggleDone: () -> Void
    let onTap: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var checkScale: CGFloat = 1.0

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // Checkbox
            Button(action: {
                if !reminder.done {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                        checkScale = 1.3
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                            checkScale = 1.0
                        }
                    }
                }
                onToggleDone()
            }) {
                ZStack {
                    Circle()
                        .strokeBorder(reminder.done ? Color.clear : Color("Border"), lineWidth: 2)
                        .background(Circle().fill(reminder.done ? Color("TextPrimary") : Color.clear))
                        .frame(width: 24, height: 24)

                    if reminder.done {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .scaleEffect(checkScale)
            }
            .buttonStyle(.plain)
            .padding(.top, 2)

            // Content
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(reminder.title)
                        .font(.system(size: 18, weight: .bold))
                        .strikethrough(reminder.done)
                        .foregroundColor(Color("TextPrimary"))

                    dateBadge
                }

                if !reminder.note.isEmpty {
                    Text(reminder.note)
                        .font(.system(size: 14))
                        .foregroundColor(Color("TextSecondary"))
                        .lineLimit(isExpanded ? nil : 1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture { onTap() }

            // Actions
            VStack(spacing: 0) {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.system(size: 14))
                        .foregroundColor(Color("TextSecondary"))
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                        .foregroundColor(Color("TextSecondary"))
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background(Color("CardBackground"))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.04), radius: 3, y: 1)
        .opacity(reminder.done ? 0.4 : 1.0)
    }

    @ViewBuilder
    private var dateBadge: some View {
        switch reminder.dateLabel {
        case .today:
            Text("Today")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color("Accent"))
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Color("AccentLight"))
                .clipShape(Capsule())
        case .overdue:
            Text("Overdue")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color("Overdue"))
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Color("OverdueLight"))
                .clipShape(Capsule())
        case .future(let label):
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color("TextSecondary"))
        case .none:
            EmptyView()
        }
    }
}
