import SwiftUI

struct TaskRowView: View {
    let task: Task
    let isExpanded: Bool
    let onToggle: () -> Void
    let onTap: () -> Void
    let onTitleChange: (String) -> Void
    let onNotesChange: (String?) -> Void

    @State private var isEditingTitle: Bool = false
    @State private var editingTitleText: String = ""
    @State private var notesText: String = ""
    @FocusState private var isTitleFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Button(action: onToggle) {
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(task.isCompleted ? .secondary : .accentColor)
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 2) {
                    if isEditingTitle {
                        TextField("Task title", text: $editingTitleText)
                            .textFieldStyle(.plain)
                            .focused($isTitleFocused)
                            .onSubmit { commitTitleEdit() }
                    } else {
                        Text(task.title)
                            .strikethrough(task.isCompleted)
                            .foregroundColor(task.isCompleted ? .secondary : .primary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                            .onTapGesture(count: 2) {
                                editingTitleText = task.title
                                isEditingTitle = true
                                isTitleFocused = true
                            }
                    }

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

                Button(action: onTap) {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(width: 24, height: 24)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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
        .onChange(of: isTitleFocused) { focused in
            if !focused && isEditingTitle {
                commitTitleEdit()
            }
        }
    }

    private func commitTitleEdit() {
        isEditingTitle = false
        let trimmed = editingTitleText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty && trimmed != task.title {
            onTitleChange(trimmed)
        }
    }
}
