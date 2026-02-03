import SwiftUI

struct ContentView: View {
    @EnvironmentObject var taskStore: TaskStore
    @State private var newTaskText = ""
    @State private var expandedTaskId: UUID?
    @FocusState private var isInputFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            TaskInputView(text: $newTaskText, isFocused: $isInputFocused) {
                taskStore.addTask(title: newTaskText)
                newTaskText = ""
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    TaskListView(
                        title: "To Do",
                        tasks: taskStore.pendingTasks,
                        expandedTaskId: expandedTaskId,
                        onToggle: { task in taskStore.toggleTask(task) },
                        onTap: { task in toggleExpanded(task) },
                        onNotesChange: { task, notes in taskStore.updateTaskNotes(task, notes: notes) }
                    )

                    TaskListView(
                        title: "Done",
                        tasks: taskStore.completedTasks,
                        expandedTaskId: expandedTaskId,
                        onToggle: { task in taskStore.toggleTask(task) },
                        onTap: { task in toggleExpanded(task) },
                        onNotesChange: { task, notes in taskStore.updateTaskNotes(task, notes: notes) }
                    )
                }
            }

            if taskStore.hasCompletedTasks {
                Divider()

                Button("Clear completed") {
                    taskStore.clearCompleted()
                }
                .buttonStyle(.plain)
                .foregroundColor(.accentColor)
            }

            Divider()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
        }
        .padding()
        .frame(width: 280, height: 400)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isInputFocused = true
            }
        }
    }

    private func toggleExpanded(_ task: Task) {
        if expandedTaskId == task.id {
            expandedTaskId = nil
        } else {
            expandedTaskId = task.id
        }
    }
}
