import Foundation
import SwiftData
import WidgetKit

public actor FeedRefreshService {
    public static let shared = FeedRefreshService()
    public static let lastRefreshDateKey = "lastFeedRefreshAt"

    private let httpClient: FeedHTTPClientProtocol
    private let modelContainer: ModelContainer
    private let pruningService: DataPruningService
    private let notificationSender: NotificationSending
    private var refreshingFeedIDs: Set<UUID> = []

    public init(
        httpClient: FeedHTTPClientProtocol = FeedHTTPClient(),
        modelContainer: ModelContainer? = nil,
        notificationSender: NotificationSending = NotificationManager.shared
    ) {
        self.httpClient = httpClient
        let container = modelContainer ?? PersistenceController.shared.container
        self.modelContainer = container
        self.pruningService = DataPruningService(modelContainer: container)
        self.notificationSender = notificationSender
    }

    /// Refresh a single feed by ID
    public func refreshFeed(id feedID: UUID, updateWidgetAndBadge: Bool = true) async throws {
        let notifyIds = try await refreshSingleFeed(id: feedID, isBackground: false)
        if !notifyIds.isEmpty {
            await notifyForSiftFeedAdditions(newlyInsertedIDs: notifyIds, isBackground: false)
        }

        if updateWidgetAndBadge {
            await MainActor.run {
                ArticleEnrichmentQueue.shared.scheduleRecentItems(in: modelContainer)
            }
            await WidgetSnapshotManager.shared.updateSnapshot(in: modelContainer)
            await MainActor.run {
                WidgetCenter.shared.reloadAllTimelines()
            }
            refreshBadge()
        }
    }

    /// Internal single-feed worker returning IDs of newly inserted items eligible for notification evaluation.
    private func refreshSingleFeed(id feedID: UUID, isBackground: Bool) async throws -> [UUID] {
        guard !refreshingFeedIDs.contains(feedID) else {
            return []
        }
        refreshingFeedIDs.insert(feedID)
        defer { refreshingFeedIDs.remove(feedID) }

        let context = ModelContext(modelContainer)
        let descriptor = FetchDescriptor<Feed>(predicate: #Predicate { $0.id == feedID })
        guard let feed = try context.fetch(descriptor).first else {
            return []
        }

        guard feed.enabled else { return [] }

        guard let feedURL = URL(string: feed.url) else {
            feed.lastRefreshAttempt = Date()
            feed.refreshError = "Invalid feed URL: \(feed.url)"
            try context.save()
            return []
        }

        let hadPriorSync = (feed.lastSuccessfulRefresh != nil || !feed.items.isEmpty)
        feed.lastRefreshAttempt = Date()

        do {
            let result = try await httpClient.fetchFeed(
                from: feedURL,
                etag: feed.etag,
                lastModified: feed.lastModified,
                timeoutInterval: isBackground ? 8.0 : nil
            )

            switch result {
            case .notModified:
                feed.lastSuccessfulRefresh = Date()
                feed.refreshError = nil
                try context.save()
                return []

            case .success(let data, let newEtag, let newLastModified, let responseURL):
                let parser = FeedParser()
                let parsedFeed = try parser.parse(data: data)

                // Update Feed metadata
                if !parsedFeed.title.isEmpty {
                    feed.title = parsedFeed.title
                }
                if let siteURL = parsedFeed.siteURL, !siteURL.isEmpty {
                    feed.siteURL = siteURL
                }
                if let feedDescription = parsedFeed.feedDescription, !feedDescription.isEmpty {
                    feed.feedDescription = feedDescription
                }
                if let icon = parsedFeed.iconURL, !icon.isEmpty {
                    feed.iconURL = icon
                }
                if responseURL.absoluteString != feed.url {
                    feed.url = responseURL.absoluteString
                }

                feed.etag = newEtag ?? feed.etag
                feed.lastModified = newLastModified ?? feed.lastModified
                feed.lastSuccessfulRefresh = Date()
                feed.refreshError = nil

                // Deduplicate and insert items
                let newlyInserted = merge(parsedItems: parsedFeed.items, into: feed, context: context)
                try context.save()

                if !isBackground {
                    let faviconURL = FaviconFetcher.faviconURL(for: feed.siteURL, feedURLString: feed.url, iconURLString: feed.iconURL)
                    if let faviconURL {
                        Task { @MainActor in
                            _ = await FaviconManager.shared.fetchFavicon(for: faviconURL)
                        }
                    }
                }

                // Suppress initial-import backlog floods; only notify after a feed has synced at least once.
                return hadPriorSync ? newlyInserted.map(\.id) : []
            }
        } catch {
            feed.refreshError = error.localizedDescription
            try context.save()
            throw error
        }
    }

    /// Refresh all enabled feeds with bounded concurrency.
    /// When `isBackground` is true, uses tighter network timeouts and skips heavy HTML scraping /
    /// on-device LLM enrichment so iOS `BGAppRefreshTask` completes reliably within its OS budget.
    public func refreshAllFeeds(isBackground: Bool = false) async {
        let context = ModelContext(modelContainer)
        let descriptor = FetchDescriptor<Feed>(predicate: #Predicate { $0.enabled })
        let feedIDs: [UUID]
        do {
            feedIDs = try context.fetch(descriptor).map { $0.id }
        } catch {
            print("Failed to fetch feeds for refreshAllFeeds: \(error)")
            return
        }

        let maxConcurrent = isBackground ? 6 : 4
        var allNewlyInsertedIDs: [UUID] = []

        await withTaskGroup(of: [UUID].self) { group in
            var activeCount = 0
            for feedID in feedIDs {
                if Task.isCancelled { break }
                if activeCount >= maxConcurrent {
                    if let ids = await group.next() {
                        allNewlyInsertedIDs.append(contentsOf: ids)
                    }
                    activeCount -= 1
                }
                activeCount += 1
                group.addTask {
                    guard !Task.isCancelled else { return [] }
                    do {
                        return try await self.refreshSingleFeed(id: feedID, isBackground: isBackground)
                    } catch {
                        print("Feed refresh failed for \(feedID): \(error)")
                        return []
                    }
                }
            }
            for await ids in group {
                allNewlyInsertedIDs.append(contentsOf: ids)
            }
        }

        UserDefaults.standard.set(Date(), forKey: Self.lastRefreshDateKey)

        // Evaluate notifications once across the entire library so only stories that genuinely
        // make it into the curated SIFT Feed trigger alerts (with cross-source deduplication).
        if !allNewlyInsertedIDs.isEmpty {
            await notifyForSiftFeedAdditions(newlyInsertedIDs: allNewlyInsertedIDs, isBackground: isBackground)
        }

        // Update Widget snapshot and badge in both foreground and background refreshes
        await WidgetSnapshotManager.shared.updateSnapshot(in: modelContainer)
        await MainActor.run {
            WidgetCenter.shared.reloadAllTimelines()
        }
        refreshBadge()

        guard !isBackground, !Task.isCancelled else { return }

        await MainActor.run {
            ArticleEnrichmentQueue.shared.scheduleRecentItems(in: modelContainer)
        }

        // Automatically prune expired articles according to user retention setting (0 = Keep All, default = 30 days)
        let effectiveRetention = (UserDefaults.standard.object(forKey: "articleRetentionDays") as? Int) ?? 30
        _ = try? await pruningService.prune(readRetentionDays: effectiveRetention)
    }

    /// Selects and awaits notifications strictly for newly arrived articles that enter SIFT Feed.
    private func notifyForSiftFeedAdditions(newlyInsertedIDs: [UUID], isBackground: Bool) async {
        let insertedSet = Set(newlyInsertedIDs)
        guard !insertedSet.isEmpty else { return }

        let context = ModelContext(modelContainer)
        let cutoff = Date().addingTimeInterval(-30 * 86_400)
        let descriptor = FetchDescriptor<FeedItem>(
            predicate: #Predicate { $0.publicationDate >= cutoff || $0.isStarred },
            sortBy: [SortDescriptor(\.publicationDate, order: .reverse)]
        )
        guard let candidatePool = try? context.fetch(descriptor), !candidatePool.isEmpty else {
            return
        }

        let newlyInserted = candidatePool.filter { insertedSet.contains($0.id) }
        let winners = SmartFeedFilter.selectNotificationArticles(
            fromNewlyInserted: newlyInserted,
            allArticles: candidatePool
        )

        for article in winners {
            guard let feed = article.feed else { continue }
            let faviconURL = FaviconFetcher.faviconURL(
                for: feed.siteURL,
                feedURLString: feed.url,
                iconURLString: feed.iconURL
            )
            await notificationSender.sendArticleNotification(
                articleTitle: article.title,
                feedTitle: feed.title,
                articleID: article.id,
                feedID: feed.id,
                faviconURL: faviconURL,
                allowNetworkAttachmentFetch: !isBackground
            )
        }
    }

    /// Recomputes the total unread count and updates the app icon / dock badge.
    private func refreshBadge() {
        let context = ModelContext(modelContainer)
        let descriptor = FetchDescriptor<FeedItem>(predicate: #Predicate { !$0.isRead })
        let count = (try? context.fetchCount(descriptor)) ?? 0
        notificationSender.updateBadgeCount(count)
    }

    /// Merge parsed items into existing feed using deduplication logic
    /// Returns array of newly inserted FeedItem instances
    private func merge(parsedItems: [ParsedItem], into feed: Feed, context: ModelContext) -> [FeedItem] {
        let existingItems = feed.items

        var existingGuids = Set(existingItems.compactMap { $0.guid?.trimmingCharacters(in: .whitespacesAndNewlines) })
        var existingLinks = Set(existingItems.compactMap { $0.link?.trimmingCharacters(in: .whitespacesAndNewlines) })
        var existingFallbackKeys = Set(existingItems.map { item in
            "\(item.title):\(item.publicationDate.timeIntervalSince1970)"
        })

        var newlyInserted: [FeedItem] = []

        for parsed in parsedItems {
            let cleanGuid = parsed.guid?.trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanLink = parsed.link?.trimmingCharacters(in: .whitespacesAndNewlines)
            let fallbackKey = "\(parsed.title):\(parsed.publicationDate.timeIntervalSince1970)"

            var isDuplicate = false
            if let guid = cleanGuid, !guid.isEmpty {
                isDuplicate = existingGuids.contains(guid)
            } else if let link = cleanLink, !link.isEmpty {
                isDuplicate = existingLinks.contains(link)
            } else {
                isDuplicate = existingFallbackKeys.contains(fallbackKey)
            }

            guard !isDuplicate else { continue }

            let newItem = FeedItem(
                guid: cleanGuid,
                title: parsed.title,
                link: cleanLink,
                author: parsed.author,
                summary: parsed.summary,
                content: parsed.content,
                imageURL: parsed.imageURL,
                publicationDate: parsed.publicationDate,
                discoveredDate: Date(),
                isRead: false,
                isStarred: false,
                feed: feed
            )
            context.insert(newItem)
            newlyInserted.append(newItem)

            // Prevent intra-fetch duplicates within the same feed response
            if let guid = cleanGuid, !guid.isEmpty { existingGuids.insert(guid) }
            if let link = cleanLink, !link.isEmpty { existingLinks.insert(link) }
            existingFallbackKeys.insert(fallbackKey)
        }

        return newlyInserted
    }
}
