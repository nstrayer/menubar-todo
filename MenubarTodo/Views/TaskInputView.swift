import SwiftUI

struct TaskInputView: View {
    @Binding var text: String
    @FocusState.Binding var isFocused: Bool
    let onSubmit: () -> Void

    var body: some View {
        TextField("Add a task...", text: $text)
            .textFieldStyle(.plain)
            .padding(8)
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(6)
            .focused($isFocused)
            .onSubmit(onSubmit)
    }
}
