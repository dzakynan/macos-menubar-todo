import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject var store: TodoStore
    @State private var newTitle = ""
    @State private var showSettings = false
    @State private var editingTitle = false
    @State private var titleText = "My Tasks"

    var body: some View {
        VStack(spacing: 0) {

            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    if editingTitle {
                        TextField("Title", text: $titleText)
                            .textFieldStyle(.plain)
                            .font(.system(size: 15, weight: .bold))
                            .onSubmit {
                                editingTitle = false
                                store.appTitle = titleText
                                store.save()
                            }
                    } else {
                        Text(store.appTitle)
                            .font(.system(size: 15, weight: .bold))
                            .onTapGesture(count: 2) {
                                titleText = store.appTitle
                                editingTitle = true
                            }
                    }
                    Text(remainingText)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Button(action: { withAnimation { showSettings.toggle() } }) {
                    Image(systemName: "gearshape.fill")
                        .foregroundColor(showSettings ? .accentColor : .secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            if showSettings {
                SettingsView()
                    .environmentObject(store)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }

            Divider().opacity(0.4)

            if !store.items.isEmpty {
                ProgressBar(value: completionRatio)
                    .frame(height: 3)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
            }

            if store.items.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.green.opacity(0.6))
                    Text("All clear!")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(32)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(Array(store.items.enumerated()), id: \.element.id) { index, item in
                            TodoRow(item: item, index: index, total: store.items.count)
                                .environmentObject(store)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .frame(minHeight: 60, maxHeight: 220)
            }

            Divider().opacity(0.4)

            HStack(spacing: 8) {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.accentColor)
                    .font(.system(size: 16))
                TextField("Add a task...", text: $newTitle)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .onSubmit { addTask() }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            Divider().opacity(0.4)

            Button("Quit App") { NSApplication.shared.terminate(nil) }
                .buttonStyle(.plain)
                .foregroundColor(.secondary)
                .font(.system(size: 11))
                .padding(.vertical, 8)
        }
        .frame(width: 340, height: 320)
    }

    private var remainingText: String {
        let r = store.remaining
        let t = store.items.count
        if r == 0 && t > 0 { return "All done 🎉" }
        return "\(r) of \(t) remaining"
    }

    private var completionRatio: Double {
        guard !store.items.isEmpty else { return 0 }
        let done = store.items.filter { $0.isChecked }.count
        return Double(done) / Double(store.items.count)
    }

    private func addTask() {
        guard !newTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        withAnimation { store.add(title: newTitle) }
        newTitle = ""
    }
}

struct TodoRow: View {
    @EnvironmentObject var store: TodoStore
    let item: TodoItem
    let index: Int
    let total: Int
    @State private var isEditing = false
    @State private var editText = ""
    @State private var offset: CGFloat = 0
    @State private var showDelete = false
    @State private var isHovered = false

    var body: some View {
        ZStack(alignment: .trailing) {

            if showDelete {
                HStack {
                    Spacer()
                    Button(action: {
                        withAnimation { store.delete(item: item) }
                    }) {
                        Text("Delete")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .frame(maxHeight: .infinity)
                            .background(Color.red)
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 8) {

                // Up/Down — only visible on hover
                VStack(spacing: 1) {
                    Button(action: { withAnimation { store.moveUp(index: index) } }) {
                        Image(systemName: "chevron.up")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    .disabled(index == 0)

                    Button(action: { withAnimation { store.moveDown(index: index) } }) {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    .disabled(index == total - 1)
                }
                .opacity(isHovered ? 1 : 0)
                .animation(.easeInOut(duration: 0.15), value: isHovered)

                Button(action: { withAnimation { store.toggle(item) } }) {
                    Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 16))
                        .foregroundColor(item.isChecked ? .green : Color(NSColor.tertiaryLabelColor))
                }
                .buttonStyle(.plain)

                if isEditing {
                    TextField("", text: $editText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))
                        .onSubmit {
                            let trimmed = editText.trimmingCharacters(in: .whitespaces)
                            if !trimmed.isEmpty {
                                store.updateTitle(item, newTitle: trimmed)
                            }
                            isEditing = false
                        }
                } else {
                    Text(item.title)
                        .font(.system(size: 13))
                        .strikethrough(item.isChecked, color: .secondary)
                        .foregroundColor(item.isChecked ? .secondary : .primary)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                        .onTapGesture(count: 2) {
                            editText = item.title
                            isEditing = true
                        }
                }

                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isHovered ? Color(NSColor.controlBackgroundColor) : Color(NSColor.windowBackgroundColor))
            .animation(.easeInOut(duration: 0.15), value: isHovered)
            .onHover { isHovered = $0 }
            .offset(x: offset)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        if value.translation.width < 0 {
                            offset = value.translation.width
                        }
                    }
                    .onEnded { value in
                        if value.translation.width < -60 {
                            withAnimation { showDelete = true; offset = -80 }
                        } else {
                            withAnimation { showDelete = false; offset = 0 }
                        }
                    }
            )
        }
        .frame(maxWidth: .infinity)
        .clipped()
    }
}

struct ProgressBar: View {
    let value: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.secondary.opacity(0.2))
                RoundedRectangle(cornerRadius: 2)
                    .fill(value >= 1 ? Color.green : Color.accentColor)
                    .frame(width: geo.size.width * value)
                    .animation(.spring(), value: value)
            }
        }
    }
}
