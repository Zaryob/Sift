import SwiftUI
import UniformTypeIdentifiers
#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

private func makeSiftSubscribeURL(for targetURL: URL) -> URL? {
    guard let scheme = targetURL.scheme?.lowercased(),
          scheme == "http" || scheme == "https" else {
        return nil
    }
    var components = URLComponents()
    components.scheme = "sift"
    components.host = "subscribe"
    components.queryItems = [
        URLQueryItem(name: "url", value: targetURL.absoluteString)
    ]
    return components.url
}

private func extractSharedURL(from extensionContext: NSExtensionContext?) async -> URL? {
    guard let items = extensionContext?.inputItems as? [NSExtensionItem] else {
        return nil
    }

    for item in items {
        guard let attachments = item.attachments else { continue }
        for provider in attachments {
            if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                if let url = await loadURL(from: provider, typeIdentifier: UTType.url.identifier) {
                    return url
                }
            }
            if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
                if let url = await loadURL(from: provider, typeIdentifier: UTType.plainText.identifier) {
                    return url
                }
            }
        }
    }
    return nil
}

private func loadURL(from provider: NSItemProvider, typeIdentifier: String) async -> URL? {
    await withCheckedContinuation { continuation in
        provider.loadItem(forTypeIdentifier: typeIdentifier, options: nil) { item, _ in
            if let url = item as? URL {
                continuation.resume(returning: url)
            } else if let text = item as? String {
                let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                if let url = URL(string: trimmed),
                   let scheme = url.scheme?.lowercased(),
                   scheme == "http" || scheme == "https" {
                    continuation.resume(returning: url)
                } else {
                    continuation.resume(returning: nil)
                }
            } else if let data = item as? Data,
                      let text = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
                      let url = URL(string: text) {
                continuation.resume(returning: url)
            } else {
                continuation.resume(returning: nil)
            }
        }
    }
}

private struct ShareExtensionView: View {
    let sharedURL: URL?
    let isLoading: Bool
    let onOpenInSift: (URL) -> Void
    let onCancel: () -> Void

    private var accentColor: Color {
        Color(red: 1.0, green: 0.42, blue: 0.0)
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "dot.radiowaves.up.and.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(accentColor)
                    Text("Add to Sift")
                        .font(.headline)
                }
                Spacer()
                Button("Cancel", action: onCancel)
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
            }

            if isLoading {
                ProgressView("Reading link…")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
            } else if let sharedURL, let siftURL = makeSiftSubscribeURL(for: sharedURL) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(sharedURL.host() ?? sharedURL.absoluteString)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                    Text(sharedURL.absoluteString)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .truncationMode(.middle)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                Button {
                    onOpenInSift(siftURL)
                } label: {
                    Label("Discover & Subscribe in Sift", systemImage: "plus.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .tint(accentColor)
            } else {
                VStack(spacing: 6) {
                    Image(systemName: "link.badge.plus")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    Text("No web link found to subscribe.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            }
        }
        .padding(20)
        #if os(macOS)
        .frame(width: 340)
        #endif
    }
}

#if os(iOS)
@objc(ShareViewController)
final class ShareViewController: UIViewController {
    private var hostingController: UIHostingController<ShareExtensionView>?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        render(sharedURL: nil, isLoading: true)

        Task { @MainActor in
            let url = await extractSharedURL(from: extensionContext)
            self.render(sharedURL: url, isLoading: false)
        }
    }

    private func render(sharedURL: URL?, isLoading: Bool) {
        let rootView = ShareExtensionView(
            sharedURL: sharedURL,
            isLoading: isLoading,
            onOpenInSift: { [weak self] siftURL in
                self?.openInContainingApp(siftURL)
            },
            onCancel: { [weak self] in
                self?.extensionContext?.completeRequest(returningItems: nil)
            }
        )

        if let hostingController {
            hostingController.rootView = rootView
            return
        }

        let hosting = UIHostingController(rootView: rootView)
        addChild(hosting)
        hosting.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hosting.view)
        NSLayoutConstraint.activate([
            hosting.view.topAnchor.constraint(equalTo: view.topAnchor),
            hosting.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hosting.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hosting.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        hosting.didMove(toParent: self)
        self.hostingController = hosting
    }

    private func openInContainingApp(_ url: URL) {
        var responder: UIResponder? = self
        while let current = responder {
            if let application = current as? UIApplication {
                application.open(url, options: [:]) { [weak self] _ in
                    self?.extensionContext?.completeRequest(returningItems: nil)
                }
                return
            }
            responder = current.next
        }

        extensionContext?.open(url) { [weak self] _ in
            self?.extensionContext?.completeRequest(returningItems: nil)
        }
    }
}
#elseif os(macOS)
@objc(ShareViewController)
final class ShareViewController: NSViewController {
    private var hostingView: NSHostingView<ShareExtensionView>?

    override func loadView() {
        let initial = ShareExtensionView(
            sharedURL: nil,
            isLoading: true,
            onOpenInSift: { [weak self] siftURL in
                NSWorkspace.shared.open(siftURL)
                self?.extensionContext?.completeRequest(returningItems: nil)
            },
            onCancel: { [weak self] in
                self?.extensionContext?.completeRequest(returningItems: nil)
            }
        )
        let hosting = NSHostingView(rootView: initial)
        self.hostingView = hosting
        self.view = hosting
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        Task { @MainActor in
            let url = await extractSharedURL(from: extensionContext)
            self.hostingView?.rootView = ShareExtensionView(
                sharedURL: url,
                isLoading: false,
                onOpenInSift: { [weak self] siftURL in
                    NSWorkspace.shared.open(siftURL)
                    self?.extensionContext?.completeRequest(returningItems: nil)
                },
                onCancel: { [weak self] in
                    self?.extensionContext?.completeRequest(returningItems: nil)
                }
            )
        }
    }
}
#endif
