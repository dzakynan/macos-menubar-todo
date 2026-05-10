import SwiftUI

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
                        TextField("Title", text: $titleText, onCommit: {
                            editingTitle = false
                            store.appTitle = titleText
                            store.save()
                        })
                        .textFieldStyle(.plain)
                        .font(.system(size: 15, weight: .bold))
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
                List {
                    ForEach(store.items) { item in
                        TodoRow(item: item)
                            .environmentObject(store)
                            .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 4, trailing: 12))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                    .onMove(perform: store.move)
                    .onDelete(perform: store.delete)
                }
                .listStyle(.plain)
                .frame(minHeight: 100, maxHeight: 800)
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
        .frame(minHeight: 100, maxHeight: .infinity)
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

    var body: some View {
        HStack(spacing: 10) {
            Button(action: { withAnimation { store.toggle(item) } }) {
                Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 16))
                    .foregroundColor(item.isChecked ? .green : Color(NSColor.tertiaryLabelColor))
            }
            .buttonStyle(.plain)

            Text(item.title)
                .font(.system(size: 13))
                .strikethrough(item.isChecked, color: .secondary)
                .foregroundColor(item.isChecked ? .secondary : .primary)
                .lineLimit(2)

            Spacer()
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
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
