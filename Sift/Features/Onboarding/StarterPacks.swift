import Foundation

/// Represents a single curated RSS/Atom feed recommended to new users.
public struct StarterFeedItem: Identifiable, Hashable, Sendable {
    public var id: String { url }
    public let title: String
    public let url: String
    public let category: String

    public init(title: String, url: String, category: String) {
        self.title = title
        self.url = url
        self.category = category
    }
}

/// Represents a thematic collection of feeds for quick onboarding.
public struct StarterPack: Identifiable, Hashable, Sendable {
    public var id: String { title }
    public let title: String
    public let subtitle: String
    public let iconName: String
    public let feeds: [StarterFeedItem]

    /// Public, non-paywalled feeds from official open-source projects,
    /// standards bodies, public agencies, and Creative Commons publishers.
    public static let allPacks: [StarterPack] = [
        StarterPack(
            title: "Open Source & Engineering",
            subtitle: "GitHub Blog, Rust Blog, Mozilla Hacks, Hacker News",
            iconName: "cpu",
            feeds: [
                StarterFeedItem(title: "GitHub Blog", url: "https://github.blog/feed/", category: "Engineering"),
                StarterFeedItem(title: "Rust Blog", url: "https://blog.rust-lang.org/feed.xml", category: "Engineering"),
                StarterFeedItem(title: "Mozilla Hacks", url: "https://hacks.mozilla.org/feed/", category: "Engineering"),
                StarterFeedItem(title: "Hacker News", url: "https://news.ycombinator.com/rss", category: "Technology")
            ]
        ),
        StarterPack(
            title: "Apple & Swift",
            subtitle: "Swift.org Blog, Apple Developer News, WebKit",
            iconName: "applelogo",
            feeds: [
                StarterFeedItem(title: "Swift.org Blog", url: "https://www.swift.org/atom.xml", category: "Development"),
                StarterFeedItem(title: "Apple Developer News", url: "https://developer.apple.com/news/rss/news.rss", category: "Apple"),
                StarterFeedItem(title: "WebKit Blog", url: "https://webkit.org/feed/", category: "Development")
            ]
        ),
        StarterPack(
            title: "Web & Digital Rights",
            subtitle: "web.dev, W3C News, EFF Updates",
            iconName: "globe",
            feeds: [
                StarterFeedItem(title: "web.dev", url: "https://web.dev/feed.xml", category: "Web"),
                StarterFeedItem(title: "W3C News", url: "https://www.w3.org/news/feed/", category: "Standards"),
                StarterFeedItem(title: "EFF Updates", url: "https://www.eff.org/rss/updates.xml", category: "Privacy")
            ]
        ),
        StarterPack(
            title: "Science & Open Culture",
            subtitle: "NASA, Wikimedia Diff, Public Domain Review",
            iconName: "atom",
            feeds: [
                StarterFeedItem(title: "NASA Breaking News", url: "https://www.nasa.gov/news-release/feed/", category: "Science"),
                StarterFeedItem(title: "Wikimedia Diff", url: "https://diff.wikimedia.org/feed/", category: "Knowledge"),
                StarterFeedItem(title: "The Public Domain Review", url: "https://publicdomainreview.org/rss.xml", category: "Culture")
            ]
        )
    ]
}
