import SwiftUI
import UIKit

struct ManualXImportView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.oshiPalette) private var palette
    @State private var viewModel = ManualXImportViewModel()

    let onImport: (PendingShareImport) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                OshiCanvasBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        header

                        if let suggestion = viewModel.clipboardSuggestion {
                            clipboardSuggestion(suggestion)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 18) {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Label("manual_import.url.label", systemImage: "link")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(.primary)

                                    Spacer()

                                    if !viewModel.urlString.isEmpty {
                                        Button {
                                            viewModel.urlString = ""
                                            viewModel.errorMessage = nil
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundStyle(.secondary)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }

                                TextField(
                                    "manual_import.url.placeholder",
                                    text: $viewModel.urlString,
                                    axis: .vertical
                                )
                                .keyboardType(.URL)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .lineLimit(2...4)
                                .padding(14)
                                .background(
                                    palette.colorScheme == .dark
                                        ? Color.white.opacity(0.06)
                                        : Color.black.opacity(0.035),
                                    in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                                )
                                .overlay {
                                    RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                                        .stroke(
                                            viewModel.errorMessage != nil ? Color.red.opacity(0.6) : palette.hairline,
                                            lineWidth: 0.9
                                        )
                                }
                                .onChange(of: viewModel.urlString) { _, _ in
                                    viewModel.errorMessage = nil
                                }

                                if let errorMessage = viewModel.errorMessage {
                                    Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                                        .font(.footnote.weight(.medium))
                                        .foregroundStyle(.red)
                                }
                            }
                        }

                        Button {
                            Task {
                                if let draft = await viewModel.importDraft() {
                                    onImport(draft)
                                }
                            }
                        } label: {
                            Group {
                                if viewModel.isLoading {
                                    ProgressView()
                                        .tint(palette.onAccent)
                                } else {
                                    Label("manual_import.action", systemImage: "square.and.arrow.down")
                                        .font(.headline.weight(.bold))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                        }
                        .buttonStyle(.glassProminent)
                        .disabled(!viewModel.canImport)
                        .accessibilityIdentifier("manualXImportButton")
                    }
                    .padding(20)
                }
                .scrollDismissesKeyboard(.interactively)
                .scrollIndicators(.hidden)
            }
            .navigationTitle("manual_import.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("common.cancel") { dismiss() }
                }
            }
            .task {
                withAnimation(DesignMotion.snappy) {
                    viewModel.checkClipboard(text: UIPasteboard.general.string)
                }
            }
        }
    }

    private var header: some View {
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 18) {
            HStack(alignment: .top, spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(palette.accentGradient)
                        .frame(width: 50, height: 50)

                    Image(systemName: "link.badge.plus")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(palette.onAccent)
                }
                .shadow(color: palette.primary.opacity(0.32), radius: 10, y: 4)

                Text("manual_import.message")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func clipboardSuggestion(_ url: URL) -> some View {
        Button {
            withAnimation(DesignMotion.snappy) {
                viewModel.useClipboardSuggestion()
            }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "doc.on.clipboard.fill")
                        .foregroundStyle(palette.primary)
                    Text("manual_import.clipboard.title")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.primary)
                }

                Text(url.absoluteString)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                HStack(spacing: 4) {
                    Text("manual_import.clipboard.action")
                        .font(.caption.weight(.bold))
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.caption)
                }
                .foregroundStyle(palette.primary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .contentShape(.rect)
        }
        .buttonStyle(OshiPressButtonStyle(scale: 0.98))
        .glassEffect(.regular.tint(palette.primary.opacity(0.16)), in: .rect(cornerRadius: DesignRadius.large))
    }
}
