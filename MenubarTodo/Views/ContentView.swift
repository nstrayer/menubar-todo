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

            List {
                if taskStore.pendingTasks.isEmpty {
                    Text("No tasks")
                        .foregroundColor(.gray)
                        .italic()
                } else {
                    ForEach(taskStore.pendingTasks) { task in
                        TaskRowView(
                            task: task,
                            isExpanded: expandedTaskId == task.id,
                            onToggle: { taskStore.toggleTask(task) },
                            onTap: { toggleExpanded(task) },
                            onTitleChange: { title in taskStore.updateTaskTitle(task, title: title) },
                            onNotesChange: { notes in taskStore.updateTaskNotes(task, notes: notes) }
                        )
                        .listRowSeparator(.hidden)
                    }
                    .onMove(perform: taskStore.movePendingTask)
                }

                Section("Done") {
                    if taskStore.completedTasks.isEmpty {
                        Text("No tasks")
                            .foregroundColor(.gray)
                            .italic()
                    } else {
                        ForEach(taskStore.completedTasks) { task in
                            TaskRowView(
                                task: task,
                                isExpanded: expandedTaskId == task.id,
                                onToggle: { taskStore.toggleTask(task) },
                                onTap: { toggleExpanded(task) },
                                onTitleChange: { title in taskStore.updateTaskTitle(task, title: title) },
                                onNotesChange: { notes in taskStore.updateTaskNotes(task, notes: notes) }
                            )
                            .listRowSeparator(.hidden)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .focusable(false)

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
