import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: TodoStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: Binding(
                get: { store.settings.autoResetEnabled },
                set: { store.settings.autoResetEnabled = $0; store.save() }
            )) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Auto-reset at midnight")
                        .font(.system(size: 12, weight: .medium))
                    Text("Clears checkmarks daily — tasks stay")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
            }

            Button(action: { withAnimation { store.resetChecks() } }) {
                Label("Reset checks now", systemImage: "arrow.counterclockwise")
                    .font(.system(size: 11))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.secondary.opacity(0.06))
    }
}
