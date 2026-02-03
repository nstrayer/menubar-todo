import SwiftUI

struct TaskListView: View {
    let title: String
    let tasks: [Task]
    let expandedTaskId: UUID?
    let onToggle: (Task) -> Void
    let onTap: (Task) -> Void
    let onNotesChange: (Task, String?) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)

            if tasks.isEmpty {
                Text("No tasks")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .italic()
            } else {
                ForEach(tasks) { task in
                    TaskRowView(
                        task: task,
                        isExpanded: expandedTaskId == task.id,
                        onToggle: { onToggle(task) },
                        onTap: { onTap(task) },
                        onNotesChange: { notes in onNotesChange(task, notes) }
                    )
                }
            }
        }
    }
}
