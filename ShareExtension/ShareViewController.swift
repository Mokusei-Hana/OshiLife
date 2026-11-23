import UIKit
import UniformTypeIdentifiers

private struct ImportedShareInput: Sendable {
    let postURL: URL
    let imageData: Data?
}

@MainActor
final class ShareViewController: UIViewController {
    private let iconContainer = UIView()
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let spinner = UIActivityIndicatorView(style: .medium)
    private let actionButton = UIButton(type: .system)
    private var processingTask: Task<Void, Never>?
    private var hasStarted = false

    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !hasStarted else { return }
        hasStarted = true
        processingTask = Task { await processShare() }
    }

    deinit {
        processingTask?.cancel()
    }

    private func configureUI() {
        let brandSakura = UIColor(red: 0.949, green: 0.455, blue: 0.557, alpha: 1)
        view.backgroundColor = .clear
        preferredContentSize = CGSize(width: 420, height: 270)

        let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterial))
        blurView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(blurView)
        NSLayoutConstraint.activate([
            blurView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            blurView.topAnchor.constraint(equalTo: view.topAnchor),
            blurView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        iconContainer.backgroundColor = brandSakura.withAlphaComponent(0.14)
        iconContainer.layer.cornerRadius = 16
        iconContainer.layer.cornerCurve = .continuous
        iconContainer.translatesAutoresizingMaskIntoConstraints = false

        iconView.image = UIImage(systemName: "ticket.fill")
        iconView.tintColor = brandSakura
        iconView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconContainer.addSubview(iconView)

        NSLayoutConstraint.activate([
            iconContainer.widthAnchor.constraint(equalToConstant: 48),
            iconContainer.heightAnchor.constraint(equalToConstant: 48),
            iconView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor)
        ])

        titleLabel.text = String(localized: "share.title")
        titleLabel.font = .preferredFont(forTextStyle: .title3)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.textAlignment = .center

        messageLabel.text = String(localized: "share.processing")
        messageLabel.font = .preferredFont(forTextStyle: .subheadline)
        messageLabel.textColor = .secondaryLabel
        messageLabel.adjustsFontForContentSizeCategory = true
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        spinner.color = brandSakura
        spinner.startAnimating()
        actionButton.isHidden = true
        var buttonConfig = UIButton.Configuration.filled()
        buttonConfig.baseBackgroundColor = .label
        buttonConfig.baseForegroundColor = .systemBackground
        buttonConfig.cornerStyle = .capsule
        buttonConfig.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 24, bottom: 10, trailing: 24)
        actionButton.configuration = buttonConfig
        actionButton.addTarget(self, action: #selector(finish), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [iconContainer, titleLabel, spinner, messageLabel, actionButton])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        blurView.contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: blurView.contentView.layoutMarginsGuide.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: blurView.contentView.layoutMarginsGuide.trailingAnchor, constant: -12),
            stack.centerYAnchor.constraint(equalTo: blurView.contentView.centerYAnchor),
            actionButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 150)
        ])
    }

    private func processShare() async {
        do {
            let providers = extensionContext?.inputItems
                .compactMap { $0 as? NSExtensionItem }
                .flatMap { $0.attachments ?? [] } ?? []
            guard let postURL = try await findPostURL(in: providers) else {
                showResult(message: String(localized: "share.invalid_url"), button: "common.close")
                return
            }

            let input = ImportedShareInput(
                postURL: postURL,
                imageData: await firstImageData(in: providers)
            )
            var pending = try await XImportDraftBuilder().makeDraft(from: input.postURL)

            try Task.checkCancellation()
            let store = try PendingImportStore.appGroup()
            pending = try store.stage(pending, imageData: input.imageData)
            guard let handoffURL = URL(string: "\(SharedConstants.importScheme)://import/\(pending.id.uuidString)") else {
                throw PendingImportStoreError.invalidIdentifier
            }

            let didOpen = await requestOpen(handoffURL)
            if didOpen {
                extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
            } else {
                showResult(message: String(localized: "share.queued"), button: "common.done")
            }
        } catch is CancellationError {
            extensionContext?.cancelRequest(withError: CancellationError())
        } catch {
            showResult(message: error.localizedDescription, button: "common.close")
        }
    }

    private func findPostURL(in providers: [NSItemProvider]) async throws -> URL? {
        for provider in providers where provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
            if let url = try await loadURL(provider),
               let normalized = XURLValidator.normalizedPostURL(from: url) {
                return normalized
            }
        }

        for provider in providers where provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
            if let text = try await loadText(provider),
               let url = XURLValidator.firstPostURL(in: text) {
                return url
            }
        }
        return nil
    }

    private func firstImageData(in providers: [NSItemProvider]) async -> Data? {
        for provider in providers where provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
            if let data = try? await loadData(provider, type: .image),
               !data.isEmpty,
               data.count <= 25 * 1_024 * 1_024 {
                return data
            }
        }
        return nil
    }

    private func loadURL(_ provider: NSItemProvider) async throws -> URL? {
        try await withCheckedThrowingContinuation { continuation in
            provider.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) { item, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                let url: URL?
                if let value = item as? URL {
                    url = value
                } else if let value = item as? NSURL {
                    url = value as URL
                } else if let value = item as? String {
                    url = URL(string: value)
                } else {
                    url = nil
                }
                continuation.resume(returning: url)
            }
        }
    }

    private func loadText(_ provider: NSItemProvider) async throws -> String? {
        try await withCheckedThrowingContinuation { continuation in
            provider.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) { item, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                let text: String?
                if let value = item as? String {
                    text = value
                } else if let value = item as? NSAttributedString {
                    text = value.string
                } else if let value = item as? Data {
                    text = String(data: value, encoding: .utf8)
                } else {
                    text = nil
                }
                continuation.resume(returning: text)
            }
        }
    }

    private func loadData(_ provider: NSItemProvider, type: UTType) async throws -> Data {
        try await withCheckedThrowingContinuation { continuation in
            provider.loadDataRepresentation(forTypeIdentifier: type.identifier) { data, error in
                if let error { continuation.resume(throwing: error) }
                else if let data { continuation.resume(returning: data) }
                else { continuation.resume(throwing: CocoaError(.fileReadUnknown)) }
            }
        }
    }

    private func requestOpen(_ url: URL) async -> Bool {
        guard let extensionContext else { return false }
        return await withCheckedContinuation { continuation in
            extensionContext.open(url) { didOpen in
                continuation.resume(returning: didOpen)
            }
        }
    }

    private func showResult(message: String, button: LocalizedStringResource) {
        spinner.stopAnimating()
        spinner.isHidden = true
        messageLabel.text = message
        actionButton.setTitle(String(localized: button), for: .normal)
        actionButton.isHidden = false
    }

    @objc private func finish() {
        extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
    }
}
