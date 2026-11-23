import SwiftUI

/// Opens an event on tap and offers editing from the context menu.
/// Shared by every event presentation across Home and Schedule.
struct EventLinkButton<Label: View>: View {
    let event: LiveEvent
    let onOpen: (LiveEvent) -> Void
    let onEdit: (LiveEvent) -> Void
    let label: () -> Label

    init(
        event: LiveEvent,
        onOpen: @escaping (LiveEvent) -> Void,
        onEdit: @escaping (LiveEvent) -> Void,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.event = event
        self.onOpen = onOpen
        self.onEdit = onEdit
        self.label = label
    }

    var body: some View {
        Button {
            onOpen(event)
        } label: {
            label()
        }
        .buttonStyle(OshiPressButtonStyle(scale: 0.978))
        .contextMenu {
            Button("common.edit", systemImage: "pencil") {
                onEdit(event)
            }
        }
    }
}
