import SwiftUI

struct TicketEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.oshiPalette) private var palette
    @State private var name = ""
    @State private var priceText = ""
    @State private var seatNumberText = ""
    @State private var descriptionText = ""

    let onAdd: (String, Int?, String?, String?) -> Void

    private var canAdd: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                OshiCanvasBackground()

                ScrollView {
                    OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 18) {
                        VStack(alignment: .leading, spacing: 14) {
                            OshiFieldRow("field.ticket_name") {
                                TextField("field.ticket_name", text: $name)
                            }

                            OshiFieldRow("field.ticket_price") {
                                HStack(spacing: 6) {
                                    Text("¥")
                                        .font(.headline.weight(.bold))
                                        .foregroundStyle(palette.primary)
                                    TextField("field.ticket_price", text: $priceText)
                                        .keyboardType(.numberPad)
                                        .monospacedDigit()
                                }
                            }

                            OshiFieldRow("field.ticket_seat") {
                                TextField("field.ticket_seat_placeholder", text: $seatNumberText)
                                    .textInputAutocapitalization(.characters)
                                    .autocorrectionDisabled()
                            }

                            OshiFieldRow("field.ticket_description") {
                                TextField("field.ticket_description", text: $descriptionText, axis: .vertical)
                                    .lineLimit(1...3)
                            }
                        }
                    }
                    .padding(18)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("ticket.add")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("common.cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("common.save") {
                        onAdd(
                            name,
                            Int(priceText.trimmingCharacters(in: .whitespaces)),
                            seatNumberText,
                            descriptionText
                        )
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .disabled(!canAdd)
                }
            }
        }
    }
}
