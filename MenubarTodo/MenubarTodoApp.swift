import SwiftUI

@main
struct MenubarTodoApp: App {
    @StateObject private var taskStore = TaskStore()

    var body: some Scene {
        MenuBarExtra {
            ContentView()
                .environmentObject(taskStore)
        } label: {
            Image(systemName: "checkmark")
        }
        .menuBarExtraStyle(.window)
    }
}
