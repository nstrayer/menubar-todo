# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build and Run

This is an Xcode project. Build and run using:

```bash
# Build from command line
xcodebuild -scheme MenubarTodo -configuration Debug build

# Open in Xcode
open MenubarTodo.xcodeproj
```

The app runs from the menu bar (no Dock icon). Click the checkmark icon in the menu bar to open the task popover.

## Architecture

MenubarTodo is a macOS menu bar app built with SwiftUI using MVVM architecture.

**App Entry Point**: `MenubarTodoApp.swift` - Uses `MenuBarExtra` with `.window` style to create the popover UI.

**Data Flow**:
- `TaskStore` (ObservableObject) is the single source of truth, injected via `@EnvironmentObject`
- Tasks persist to `UserDefaults` with key `com.menubar-todo.tasks`
- New tasks insert at index 0 (top of list)

**View Hierarchy**:
- `ContentView` - Main container with input field, scrollable task lists, and clear button
- `TaskInputView` - Text field with auto-focus on appear
- `TaskListView` - Reusable section for "To Do" and "Done" lists
- `TaskRowView` - Individual task with toggle button

**Model**: `Task` - Simple struct with `id`, `title`, `isCompleted`. Conforms to `Identifiable`, `Codable`, `Equatable`.
