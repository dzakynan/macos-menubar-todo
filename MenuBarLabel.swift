import SwiftUI

struct MenuBarLabel: View {
    @EnvironmentObject var store: TodoStore

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: store.remaining == 0 ? "checkmark.circle.fill" : "checkmark.circle")
            if store.remaining > 0 {
                Text("\(store.remaining)")
                    .font(.system(size: 12, weight: .medium))
            }
        }
    }
}
