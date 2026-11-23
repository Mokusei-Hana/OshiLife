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
                    VStack(alignment: .leading, spacing: 18) {
                        header

                        if let suggestion = viewModel.clipboardSuggestion {
                            clipboardSuggestion(suggestion)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 18) {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("manual_import.url.label")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(.secondary)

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
                                .padding(13)
                                .background(
                                    palette.surfaceSubtle,
                                    in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                                )
                                .overlay {
                                    RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                                        .stroke(
                                            viewModel.errorMessage != nil ? ThemeSystem.errorColor.opacity(0.6) : palette.hairline,
                                            lineWidth: 0.9
                                        )
                                }
                                .onChange(of: viewModel.urlString) { _, _ in
                                    viewModel.errorMessage = nil
                                }

                                if let errorMessage = viewModel.errorMessage {
                                    Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                                        .font(.footnote.weight(.medium))
                                        .foregroundStyle(ThemeSystem.errorColor)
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
                                    HStack(spacing: 8) {
                                        Image(systemName: "square.and.arrow.down")
                                            .font(.subheadline.weight(.bold))
                                        Text("manual_import.action")
                                            .font(.subheadline.weight(.bold))
                                    }
                                }
                            }
                            .foregroundStyle(palette.onAccent)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                viewModel.canImport ? palette.primary : palette.primary.opacity(0.35),
                                in: .capsule
                            )
                        }
                        .buttonStyle(OshiPressButtonStyle(scale: 0.98))
                        .disabled(!viewModel.canImport)
                        .accessibilityIdentifier("manualXImportButton")
                    }
                    .padding(18)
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
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 16) {
            HStack(alignment: .top, spacing: 14) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(palette.ink)
                    .frame(width: 44, height: 44)
                    .overlay {
                        Image(systemName: "link.badge.plus")
                            .font(.body.weight(.bold))
                            .foregroundStyle(palette.onInk)
                    }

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
            OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 16, tinted: true) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "doc.on.clipboard.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(palette.primary)
                        Text("manual_import.clipboard.title")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.primary)
                    }

                    Text(url.absoluteString)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)

                    Text("manual_import.clipboard.action")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(palette.primary)
                        .padding(.top, 2)
                }
            }
        }
        .buttonStyle(OshiPressButtonStyle(scale: 0.98))
    }
}
