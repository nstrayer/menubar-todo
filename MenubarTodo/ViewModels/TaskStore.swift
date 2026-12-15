import Foundation

class TaskStore: ObservableObject {
    @Published var tasks: [Task] = []

    private let storageKey = "com.menubar-todo.tasks"

    var pendingTasks: [Task] {
        tasks.filter { !$0.isCompleted }
    }

    var completedTasks: [Task] {
        tasks.filter { $0.isCompleted }
    }

    var hasCompletedTasks: Bool {
        !completedTasks.isEmpty
    }

    init() {
        load()
    }

    func addTask(title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let task = Task(title: trimmed)
        tasks.insert(task, at: 0)
        save()
    }

    func toggleTask(_ task: Task) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isCompleted.toggle()
        save()
    }

    func clearCompleted() {
        tasks.removeAll { $0.isCompleted }
        save()
    }

    func updateTaskTitle(_ task: Task, title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].title = trimmed
        save()
    }

    func updateTaskNotes(_ task: Task, notes: String?) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        let trimmed = notes?.trimmingCharacters(in: .whitespacesAndNewlines)
        tasks[index].notes = (trimmed?.isEmpty ?? true) ? nil : trimmed
        save()
    }

    func movePendingTask(from source: IndexSet, to destination: Int) {
        var pendingIds = pendingTasks.map { $0.id }
        pendingIds.move(fromOffsets: source, toOffset: destination)

        let reorderedPending = pendingIds.compactMap { id in tasks.first { $0.id == id } }
        let completed = completedTasks
        tasks = reorderedPending + completed
        save()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(tasks) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([Task].self, from: data) else { return }
        tasks = decoded
    }
}
