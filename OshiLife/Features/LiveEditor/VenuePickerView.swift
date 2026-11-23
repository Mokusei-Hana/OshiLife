import MapKit
import SwiftUI

struct VenuePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.oshiPalette) private var palette
    @State private var search = VenueSearchService()

    let onSelect: (VenueSelection) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                OshiCanvasBackground()

                Group {
                    if search.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        promptCard
                            .padding(20)
                    } else if search.suggestions.isEmpty, search.errorMessage == nil {
                        ContentUnavailableView.search(text: search.query)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 10) {
                                ForEach(Array(search.suggestions.enumerated()), id: \.offset) { _, suggestion in
                                    suggestionButton(suggestion)
                                }
                            }
                            .padding(16)
                        }
                        .scrollIndicators(.hidden)
                    }
                }
            }
            .navigationTitle("venue.picker.title")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $search.query, prompt: "venue.search.placeholder")
            .searchPresentationToolbarBehavior(.avoidHidingContent)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("common.cancel") { dismiss() }
                }
            }
            .overlay {
                if search.isResolving {
                    ProgressView("common.loading")
                        .padding(24)
                        .glassEffect(.regular, in: .rect(cornerRadius: 20))
                }
            }
            .alert("common.error", isPresented: Binding(
                get: { search.errorMessage != nil },
                set: { if !$0 { search.errorMessage = nil } }
            )) {
                Button("common.ok") { search.errorMessage = nil }
            } message: {
                Text(search.errorMessage ?? "")
            }
        }
    }

    private var promptCard: some View {
        OshiSurfaceCard(cornerRadius: DesignRadius.hero, padding: 26) {
            VStack(spacing: 12) {
                Image(systemName: "mappin.and.ellipse")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(ThemeSystem.locationColor)
                    .frame(width: 56, height: 56)
                    .background(ThemeSystem.locationColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                Text("venue.search.prompt.title")
                    .font(.headline.weight(.bold))

                Text("venue.search.prompt.message")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func suggestionButton(_ suggestion: MKLocalSearchCompletion) -> some View {
        Button {
            Task {
                if let selection = await search.resolve(suggestion) {
                    onSelect(selection)
                    dismiss()
                }
            }
        } label: {
            OshiSurfaceCard(cornerRadius: DesignRadius.medium, padding: 14) {
                HStack(spacing: 12) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(ThemeSystem.locationColor)
                        .frame(width: 36, height: 36)
                        .background(
                            ThemeSystem.locationColor.opacity(0.12),
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(suggestion.title)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if !suggestion.subtitle.isEmpty {
                            Text(suggestion.subtitle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .buttonStyle(OshiPressButtonStyle(scale: 0.98))
        .disabled(search.isResolving)
    }
}
