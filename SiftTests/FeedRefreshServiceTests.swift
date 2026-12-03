import XCTest
import SwiftData
@testable import Sift

final class MockFeedHTTPClient: FeedHTTPClientProtocol, @unchecked Sendable {
    var resultToReturn: Result<FeedFetchResult, Error>?
    var resultsByURL: [URL: Result<FeedFetchResult, Error>] = [:]
    var lastRequestedETag: String?
    var lastRequestedLastModified: String?
    var lastTimeoutInterval: TimeInterval?

    func fetchFeed(
        from url: URL,
        etag: String?,
        lastModified: String?
    ) async throws -> FeedFetchResult {
        try await fetchFeed(from: url, etag: etag, lastModified: lastModified, timeoutInterval: nil)
    }

    func fetchFeed(
        from url: URL,
        etag: String?,
        lastModified: String?,
        timeoutInterval: TimeInterval?
    ) async throws -> FeedFetchResult {
        self.lastRequestedETag = etag
        self.lastRequestedLastModified = lastModified
        self.lastTimeoutInterval = timeoutInterval

        if let perURL = resultsByURL[url] {
            return try perURL.get()
        }

        if let result = resultToReturn {
            switch result {
            case .success(let fetchResult):
                return fetchResult
            case .failure(let error):
                throw error
            }
        }
        throw URLError(.badURL)
    }
}

final class MockNotificationSender: NotificationSending, @unchecked Sendable {
    struct SentAlert {
        let articleTitle: String
        let feedTitle: String
        let articleID: UUID
        let feedID: UUID
        let allowNetworkAttachmentFetch: Bool
    }

    private let lock = NSLock()
    private(set) var sentAlerts: [SentAlert] = []
    private(set) var lastBadgeCount: Int?

    nonisolated func sendArticleNotification(
        articleTitle: String,
        feedTitle: String,
        articleID: UUID,
        feedID: UUID,
        faviconURL: URL?,
        allowNetworkAttachmentFetch: Bool
    ) async {
        lock.lock()
        sentAlerts.append(SentAlert(
            articleTitle: articleTitle,
            feedTitle: feedTitle,
            articleID: articleID,
            feedID: feedID,
            allowNetworkAttachmentFetch: allowNetworkAttachmentFetch
        ))
        lock.unlock()
    }

    nonisolated func updateBadgeCount(_ count: Int) {
        lock.lock()
        lastBadgeCount = count
        lock.unlock()
    }
}

final class FeedRefreshServiceTests: XCTestCase {
    var modelContainer: ModelContainer!
    var mockHTTPClient: MockFeedHTTPClient!

    override func setUpWithError() throws {
        let schema = Schema([Feed.self, FeedItem.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [config])
        mockHTTPClient = MockFeedHTTPClient()
    }

    override func tearDownWithError() throws {
        modelContainer = nil
        mockHTTPClient = nil
    }

    func testETagAndLastModifiedSentAndSaved() async throws {
        let feed = Feed(title: "Test Feed", url: "https://example.com/feed.xml", etag: "\"v1\"", lastModified: "Mon, 23 Sep 2026 10:00:00 GMT")
        let context = ModelContext(modelContainer)
        context.insert(feed)
        try context.save()

        let xmlData = """
        <?xml version="1.0" encoding="UTF-8"?>
        <rss version="2.0">
            <channel>
                <title>Updated Title</title>
                <item>
                    <title>Item 1</title>
                    <guid>guid-1</guid>
                </item>
            </channel>
        </rss>
        """.data(using: .utf8)!

        mockHTTPClient.resultToReturn = .success(.success(
            data: xmlData,
            etag: "\"v2\"",
            lastModified: "Mon, 23 Sep 2026 12:00:00 GMT",
            responseURL: URL(string: "https://example.com/feed.xml")!
        ))

        let refreshService = FeedRefreshService(httpClient: mockHTTPClient, modelContainer: modelContainer)
        try await refreshService.refreshFeed(id: feed.id)

        XCTAssertEqual(mockHTTPClient.lastRequestedETag, "\"v1\"")
        XCTAssertEqual(mockHTTPClient.lastRequestedLastModified, "Mon, 23 Sep 2026 10:00:00 GMT")

        let updatedFeed = try context.fetch(FetchDescriptor<Feed>()).first!
        XCTAssertEqual(updatedFeed.etag, "\"v2\"")
        XCTAssertEqual(updatedFeed.lastModified, "Mon, 23 Sep 2026 12:00:00 GMT")
        XCTAssertEqual(updatedFeed.items.count, 1)
    }

    func testHTTP304NotModified() async throws {
        let feed = Feed(title: "Unchanged Feed", url: "https://example.com/feed.xml", etag: "\"v1\"")
        let context = ModelContext(modelContainer)
        context.insert(feed)
        try context.save()

        mockHTTPClient.resultToReturn = .success(.notModified)

        let refreshService = FeedRefreshService(httpClient: mockHTTPClient, modelContainer: modelContainer)
        try await refreshService.refreshFeed(id: feed.id)

        let updatedFeed = try context.fetch(FetchDescriptor<Feed>()).first!
        XCTAssertNotNil(updatedFeed.lastSuccessfulRefresh)
        XCTAssertNil(updatedFeed.refreshError)
        XCTAssertEqual(updatedFeed.items.count, 0)
    }

    func testDeduplicationByGUIDAndLink() async throws {
        let feed = Feed(title: "Dedup Feed", url: "https://example.com/feed.xml")
        let context = ModelContext(modelContainer)
        context.insert(feed)
        
        let existingItem = FeedItem(guid: "guid-1", title: "Existing Title", link: "https://example.com/1", feed: feed)
        context.insert(existingItem)
        try context.save()

        let xmlData = """
        <?xml version="1.0" encoding="UTF-8"?>
        <rss version="2.0">
            <channel>
                <title>Dedup Feed</title>
                <item>
                    <title>Existing Title</title>
                    <guid>guid-1</guid>
                    <link>https://example.com/1</link>
                </item>
                <item>
                    <title>New Title</title>
                    <guid>guid-2</guid>
                    <link>https://example.com/2</link>
                </item>
            </channel>
        </rss>
        """.data(using: .utf8)!

        mockHTTPClient.resultToReturn = .success(.success(
            data: xmlData,
            etag: nil,
            lastModified: nil,
            responseURL: URL(string: "https://example.com/feed.xml")!
        ))

        let refreshService = FeedRefreshService(httpClient: mockHTTPClient, modelContainer: modelContainer)
        try await refreshService.refreshFeed(id: feed.id)

        let items = try context.fetch(FetchDescriptor<FeedItem>())
        XCTAssertEqual(items.count, 2)
        let guids = Set(items.compactMap { $0.guid })
        XCTAssertTrue(guids.contains("guid-1"))
        XCTAssertTrue(guids.contains("guid-2"))
    }

    func testFailureIsolation() async throws {
        let feed1 = Feed(title: "Failing Feed", url: "https://example.com/bad.xml")
        let feed2 = Feed(title: "Good Feed", url: "https://example.com/good.xml")
        let context = ModelContext(modelContainer)
        context.insert(feed1)
        context.insert(feed2)
        try context.save()

        let refreshService = FeedRefreshService(httpClient: mockHTTPClient, modelContainer: modelContainer)

        // Mock will throw URLError for bad URL by default
        await refreshService.refreshAllFeeds()

        let feeds = try context.fetch(FetchDescriptor<Feed>())
        XCTAssertEqual(feeds.count, 2)
    }

    func testFirstTimeFeedSyncDoesNotSendNotificationFlood() async throws {
        // Brand-new feed (e.g. from OPML import) has lastSuccessfulRefresh == nil and 0 existing items
        let feed = Feed(title: "Imported Tech", url: "https://example.com/new.xml")
        let context = ModelContext(modelContainer)
        context.insert(feed)
        try context.save()

        let xmlData = """
        <?xml version="1.0" encoding="UTF-8"?>
        <rss version="2.0">
            <channel>
                <title>Imported Tech</title>
                <item>
                    <title>Apple Unveils Major Breakthrough In Silicon Photonics Today</title>
                    <guid>new-1</guid>
                    <link>https://example.com/1</link>
                </item>
            </channel>
        </rss>
        """.data(using: .utf8)!

        mockHTTPClient.resultToReturn = .success(.success(
            data: xmlData,
            etag: nil,
            lastModified: nil,
            responseURL: URL(string: "https://example.com/new.xml")!
        ))

        let mockNotifier = MockNotificationSender()
        let refreshService = FeedRefreshService(
            httpClient: mockHTTPClient,
            modelContainer: modelContainer,
            notificationSender: mockNotifier
        )

        await refreshService.refreshAllFeeds(isBackground: true)

        let items = try context.fetch(FetchDescriptor<FeedItem>())
        XCTAssertEqual(items.count, 1)
        XCTAssertTrue(mockNotifier.sentAlerts.isEmpty)
    }

    func testBackgroundRefreshAwaitsAndNotifiesOnlySiftFeedWinners() async throws {
        let urlA = URL(string: "https://alpha.com/feed.xml")!
        let urlB = URL(string: "https://beta.com/feed.xml")!

        let feedA = Feed(
            title: "Alpha News",
            url: urlA.absoluteString,
            lastSuccessfulRefresh: Date().addingTimeInterval(-900)
        )
        let feedB = Feed(
            title: "Beta News",
            url: urlB.absoluteString,
            lastSuccessfulRefresh: Date().addingTimeInterval(-900)
        )
        let context = ModelContext(modelContainer)
        context.insert(feedA)
        context.insert(feedB)
        try context.save()

        // Feed A: 1 syndicated breaking story + 1 sponsored ad + 1 thin thread
        let xmlA = """
        <?xml version="1.0" encoding="UTF-8"?>
        <rss version="2.0">
            <channel>
                <title>Alpha News</title>
                <item>
                    <title>NASA Artemis Crew Completes Historic Lunar OrbitInsertion Burn</title>
                    <guid>a-1</guid>
                    <link>https://alpha.com/artemis</link>
                </item>
                <item>
                    <title>Summer Hardware Deal [sponsored] Save Big Today</title>
                    <guid>a-2</guid>
                    <link>https://alpha.com/deal</link>
                </item>
                <item>
                    <title>Weekend Open Thread</title>
                    <guid>a-3</guid>
                    <link>https://alpha.com/thread</link>
                </item>
            </channel>
        </rss>
        """.data(using: .utf8)!

        // Feed B: exact same breaking story -> SIFT Feed deduplicates to 1 representative
        let xmlB = """
        <?xml version="1.0" encoding="UTF-8"?>
        <rss version="2.0">
            <channel>
                <title>Beta News</title>
                <item>
                    <title>NASA Artemis Crew Completes Historic Lunar OrbitInsertion Burn</title>
                    <guid>b-1</guid>
                    <link>https://beta.com/artemis</link>
                </item>
            </channel>
        </rss>
        """.data(using: .utf8)!

        mockHTTPClient.resultsByURL = [
            urlA: .success(.success(data: xmlA, etag: nil, lastModified: nil, responseURL: urlA)),
            urlB: .success(.success(data: xmlB, etag: nil, lastModified: nil, responseURL: urlB))
        ]

        let mockNotifier = MockNotificationSender()
        let refreshService = FeedRefreshService(
            httpClient: mockHTTPClient,
            modelContainer: modelContainer,
            notificationSender: mockNotifier
        )

        await refreshService.refreshAllFeeds(isBackground: true)

        XCTAssertEqual(mockHTTPClient.lastTimeoutInterval, 8.0)
        XCTAssertEqual(mockNotifier.sentAlerts.count, 1)
        XCTAssertEqual(
            mockNotifier.sentAlerts.first?.articleTitle,
            "NASA Artemis Crew Completes Historic Lunar OrbitInsertion Burn"
        )
        XCTAssertEqual(mockNotifier.sentAlerts.first?.allowNetworkAttachmentFetch, false)
        XCTAssertEqual(mockNotifier.lastBadgeCount, 4)
    }
}
