import SwiftUI

struct TaskRowView: View {
    let task: Task
    let isExpanded: Bool
    let onToggle: () -> Void
    let onTap: () -> Void
    let onNotesChange: (String?) -> Void

    @State private var notesText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Button(action: onToggle) {
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(task.isCompleted ? .secondary : .accentColor)
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 2) {
                    Text(task.title)
                        .strikethrough(task.isCompleted)
                        .foregroundColor(task.isCompleted ? .secondary : .primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    if !isExpanded && task.notes != nil {
                        HStack(spacing: 2) {
                            Image(systemName: "note.text")
                                .font(.caption2)
                            Text("Has notes")
                                .font(.caption2)
                        }
                        .foregroundColor(.secondary)
                    }
                }

                Spacer()

                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                onTap()
            }

            if isExpanded {
                TextField("Add notes...", text: $notesText, axis: .vertical)
                    .textFieldStyle(.plain)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.leading, 24)
                    .lineLimit(3...6)
                    .onChange(of: notesText) { newValue in
                        onNotesChange(newValue.isEmpty ? nil : newValue)
                    }
            }
        }
        .onAppear {
            notesText = task.notes ?? ""
        }
        .onChange(of: task.notes) { newValue in
            notesText = newValue ?? ""
        }
    }
}
