import Foundation

public enum FeedParserError: Error, LocalizedError, Equatable {
    case invalidXML
    case unsupportedFormat
    case emptyData

    public var errorDescription: String? {
        switch self {
        case .invalidXML:
            return "The feed XML is invalid or malformed."
        case .unsupportedFormat:
            return "The feed format is not supported (must be RSS 2.0 or Atom)."
        case .emptyData:
            return "The feed response contained no data."
        }
    }
}

nonisolated public final class FeedParser: NSObject, XMLParserDelegate {
    private enum FeedType {
        case unknown
        case rss
        case atom
    }

    private var feedType: FeedType = .unknown
    private var currentElement: String = ""
    private var currentAttributes: [String: String] = [:]
    private var accumulatedText: String = ""

    // Feed metadata
    private var feedTitle: String = ""
    private var feedLink: String?
    private var feedDescription: String?
    private var feedIconURL: String?

    // Items accumulation
    private var items: [ParsedItem] = []

    // State tracking for RSS items
    private var inItem: Bool = false
    private var currentItemGuid: String?
    private var currentItemTitle: String = ""
    private var currentItemLink: String?
    private var currentItemAuthor: String?
    private var currentItemSummary: String?
    private var currentItemContent: String?
    private var currentItemImageURL: String?
    private var currentItemPubDateString: String?

    // State tracking for Atom entries
    private var inEntry: Bool = false
    private var currentEntryID: String?
    private var currentEntryTitle: String = ""
    private var currentEntryLink: String?
    private var currentEntryAuthor: String?
    private var currentEntrySummary: String?
    private var currentEntryContent: String?
    private var currentEntryImageURL: String?
    private var currentEntryUpdatedString: String?
    private var currentEntryPublishedString: String?
    private var inAuthorElement: Bool = false

    private static let iso8601FormatterWithMillis: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let iso8601FormatterStandard: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    private static let rfc822Formatters: [DateFormatter] = {
        let formats = [
            "EEE, dd MMM yyyy HH:mm:ss zzz",
            "EEE, dd MMM yyyy HH:mm:ss Z",
            "EEE, dd MMM yyyy HH:mm zzz",
            "EEE, dd MMM yyyy HH:mm Z",
            "dd MMM yyyy HH:mm:ss zzz",
            "dd MMM yyyy HH:mm:ss Z",
            "yyyy-MM-dd'T'HH:mm:ssZ",
            "yyyy-MM-dd HH:mm:ss"
        ]
        return formats.map { format in
            let df = DateFormatter()
            df.locale = Locale(identifier: "en_US_POSIX")
            df.dateFormat = format
            return df
        }
    }()

    nonisolated public override init() {
        super.init()
    }

    nonisolated public func parse(data: Data) throws -> ParsedFeed {
        guard !data.isEmpty else {
            throw FeedParserError.emptyData
        }

        var xmlData = data
        // Pre-sanitize raw XML data to replace undeclared HTML entities like &nbsp;, &rsquo; that break XMLParser
        if let string = String(data: data, encoding: .utf8) {
            if string.contains("&") {
                let sanitized = HTMLSanitizer.sanitizeXMLEntities(string)
                if let sanitizedData = sanitized.data(using: .utf8) {
                    xmlData = sanitizedData
                }
            }
        } else if let string = String(data: data, encoding: .isoLatin1) {
            if string.contains("&") {
                let sanitized = HTMLSanitizer.sanitizeXMLEntities(string)
                if let sanitizedData = sanitized.data(using: .isoLatin1) {
                    xmlData = sanitizedData
                }
            }
        }

        let parser = XMLParser(data: xmlData)
        parser.delegate = self
        parser.shouldProcessNamespaces = true
        parser.shouldReportNamespacePrefixes = false
        parser.shouldResolveExternalEntities = false

        guard parser.parse() else {
            if let error = parser.parserError {
                print("XML Parsing error: \(error.localizedDescription)")
            }
            throw FeedParserError.invalidXML
        }

        guard feedType != .unknown else {
            throw FeedParserError.unsupportedFormat
        }

        let cleanTitle = HTMLSanitizer.decodeEntities(feedTitle).trimmingCharacters(in: .whitespacesAndNewlines)
        let finalTitle = cleanTitle.isEmpty ? "Untitled Feed" : cleanTitle

        return ParsedFeed(
            title: finalTitle,
            siteURL: feedLink,
            feedDescription: feedDescription,
            iconURL: feedIconURL,
            items: items
        )
    }

    // MARK: - XMLParserDelegate

    public func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        let local = elementName.lowercased()
        let q = (qName?.lowercased() ?? local)
        currentElement = local
        currentAttributes = attributeDict
        accumulatedText = ""

        if feedType == .unknown {
            if local == "rss" || local == "channel" || q == "rdf:rdf" || local == "rdf" {
                feedType = .rss
            } else if local == "feed" {
                feedType = .atom
            }
        }

        if feedType == .rss {
            if local == "item" {
                inItem = true
                currentItemGuid = nil
                currentItemTitle = ""
                currentItemLink = nil
                currentItemAuthor = nil
                currentItemSummary = nil
                currentItemContent = nil
                currentItemImageURL = nil
                currentItemPubDateString = nil
            } else if inItem, local == "enclosure" {
                let type = attributeDict["type"] ?? ""
                if currentItemImageURL == nil, type.hasPrefix("image"), let url = attributeDict["url"], !url.isEmpty {
                    currentItemImageURL = url
                }
            } else if inItem, local == "thumbnail" || q == "media:thumbnail" {
                if currentItemImageURL == nil, let url = attributeDict["url"], !url.isEmpty {
                    currentItemImageURL = url
                }
            } else if inItem, (local == "content" && q.hasPrefix("media:")) || q == "media:content" {
                let medium = attributeDict["medium"] ?? ""
                let type = attributeDict["type"] ?? ""
                if currentItemImageURL == nil, medium == "image" || type.hasPrefix("image"), let url = attributeDict["url"], !url.isEmpty {
                    currentItemImageURL = url
                }
            }
        } else if feedType == .atom {
            if local == "entry" {
                inEntry = true
                currentEntryID = nil
                currentEntryTitle = ""
                currentEntryLink = nil
                currentEntryAuthor = nil
                currentEntrySummary = nil
                currentEntryContent = nil
                currentEntryImageURL = nil
                currentEntryUpdatedString = nil
                currentEntryPublishedString = nil
            } else if local == "author" {
                inAuthorElement = true
            } else if local == "link" {
                let rel = attributeDict["rel"] ?? "alternate"
                let href = attributeDict["href"]
                if rel == "alternate" || rel == "" {
                    if inEntry {
                        if currentEntryLink == nil { currentEntryLink = href }
                    } else {
                        if feedLink == nil { feedLink = href }
                    }
                } else if rel == "enclosure", inEntry, currentEntryImageURL == nil {
                    let type = attributeDict["type"] ?? ""
                    if type.hasPrefix("image"), let href = href, !href.isEmpty {
                        currentEntryImageURL = href
                    }
                }
            } else if local == "icon" || local == "logo" {
                // atom icon/logo
            } else if inEntry, local == "thumbnail" || q == "media:thumbnail" || ((local == "content" && q.hasPrefix("media:")) || q == "media:content") {
                let medium = attributeDict["medium"] ?? ""
                let type = attributeDict["type"] ?? ""
                if currentEntryImageURL == nil, medium == "image" || type.hasPrefix("image") || local == "thumbnail" || q == "media:thumbnail",
                   let url = attributeDict["url"], !url.isEmpty {
                    currentEntryImageURL = url
                }
            }
        }
    }

    public func parser(_ parser: XMLParser, foundCharacters string: String) {
        accumulatedText += string
    }

    public func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?
    ) {
        let local = elementName.lowercased()
        let q = (qName?.lowercased() ?? local)
        let text = accumulatedText.trimmingCharacters(in: .whitespacesAndNewlines)

        if feedType == .rss {
            if inItem {
                if local == "item" {
                    inItem = false
                    commitRSSItem()
                } else if local == "title" {
                    if currentItemTitle.isEmpty { currentItemTitle = text }
                } else if local == "link" {
                    if currentItemLink == nil, !text.isEmpty { currentItemLink = text }
                } else if local == "guid" {
                    if currentItemGuid == nil, !text.isEmpty { currentItemGuid = text }
                } else if local == "pubdate" || local == "date" || q == "dc:date" {
                    if currentItemPubDateString == nil, !text.isEmpty { currentItemPubDateString = text }
                } else if local == "description" {
                    if currentItemSummary == nil, !text.isEmpty { currentItemSummary = text }
                } else if local == "encoded" || q == "content:encoded" {
                    if currentItemContent == nil, !text.isEmpty { currentItemContent = text }
                } else if local == "author" || local == "creator" || q == "dc:creator" {
                    if currentItemAuthor == nil, !text.isEmpty { currentItemAuthor = text }
                }
            } else {
                if local == "title" {
                    if feedTitle.isEmpty { feedTitle = text }
                } else if local == "link" {
                    if feedLink == nil, !text.isEmpty { feedLink = text }
                } else if local == "description" {
                    if feedDescription == nil, !text.isEmpty { feedDescription = text }
                }
            }
        } else if feedType == .atom {
            if inEntry {
                if local == "entry" {
                    inEntry = false
                    commitAtomEntry()
                } else if local == "title" {
                    if currentEntryTitle.isEmpty { currentEntryTitle = text }
                } else if local == "id" {
                    if currentEntryID == nil, !text.isEmpty { currentEntryID = text }
                } else if local == "updated" {
                    if currentEntryUpdatedString == nil, !text.isEmpty { currentEntryUpdatedString = text }
                } else if local == "published" {
                    if currentEntryPublishedString == nil, !text.isEmpty { currentEntryPublishedString = text }
                } else if local == "summary" {
                    if currentEntrySummary == nil, !text.isEmpty { currentEntrySummary = text }
                } else if local == "content" {
                    if currentEntryContent == nil, !text.isEmpty { currentEntryContent = text }
                } else if local == "name", inAuthorElement {
                    if currentEntryAuthor == nil, !text.isEmpty { currentEntryAuthor = text }
                } else if local == "author" {
                    inAuthorElement = false
                }
            } else {
                if local == "title" {
                    if feedTitle.isEmpty { feedTitle = text }
                } else if local == "subtitle" {
                    if feedDescription == nil, !text.isEmpty { feedDescription = text }
                } else if local == "icon" || local == "logo" {
                    if feedIconURL == nil, !text.isEmpty { feedIconURL = text }
                } else if local == "author" {
                    inAuthorElement = false
                }
            }
        }
    }

    private func commitRSSItem() {
        let rawTitle = currentItemTitle.isEmpty ? "Untitled Article" : currentItemTitle
        let title = HTMLSanitizer.decodeEntities(rawTitle).trimmingCharacters(in: .whitespacesAndNewlines)
        let pubDate = parseDate(currentItemPubDateString) ?? Date()
        let summary = currentItemSummary.map { HTMLSanitizer.decodeEntities($0) }
        let imageURL = currentItemImageURL ?? Self.extractFirstImageURL(from: currentItemContent ?? currentItemSummary)

        let parsedItem = ParsedItem(
            guid: currentItemGuid,
            title: title,
            link: currentItemLink,
            author: currentItemAuthor,
            summary: summary,
            content: currentItemContent,
            imageURL: imageURL,
            publicationDate: pubDate
        )
        items.append(parsedItem)
    }

    private func commitAtomEntry() {
        let rawTitle = currentEntryTitle.isEmpty ? "Untitled Article" : currentEntryTitle
        let title = HTMLSanitizer.decodeEntities(rawTitle).trimmingCharacters(in: .whitespacesAndNewlines)
        let dateString = currentEntryPublishedString ?? currentEntryUpdatedString
        let pubDate = parseDate(dateString) ?? Date()
        let summary = currentEntrySummary.map { HTMLSanitizer.decodeEntities($0) }
        let imageURL = currentEntryImageURL ?? Self.extractFirstImageURL(from: currentEntryContent ?? currentEntrySummary)

        let parsedItem = ParsedItem(
            guid: currentEntryID,
            title: title,
            link: currentEntryLink,
            author: currentEntryAuthor,
            summary: summary,
            content: currentEntryContent,
            imageURL: imageURL,
            publicationDate: pubDate
        )
        items.append(parsedItem)
    }

    private static let inlineImageRegex = try? NSRegularExpression(pattern: "<img[^>]+src=[\"']([^\"']+)[\"']", options: .caseInsensitive)

    /// Falls back to the first inline `<img>` tag when the feed provides no
    /// enclosure/media:thumbnail/media:content image reference.
    private static func extractFirstImageURL(from html: String?) -> String? {
        guard let html = html, !html.isEmpty else { return nil }
        guard let regex = inlineImageRegex else { return nil }
        let range = NSRange(html.startIndex..<html.endIndex, in: html)
        guard let match = regex.firstMatch(in: html, options: [], range: range),
              let urlRange = Range(match.range(at: 1), in: html) else {
            return nil
        }
        return String(html[urlRange])
    }

    private func parseDate(_ dateString: String?) -> Date? {
        guard let dateString = dateString?.trimmingCharacters(in: .whitespacesAndNewlines), !dateString.isEmpty else { return nil }
        guard let first = dateString.first else { return nil }

        if first.isNumber {
            if let date = Self.iso8601FormatterStandard.date(from: dateString) {
                return date
            }
            if let date = Self.iso8601FormatterWithMillis.date(from: dateString) {
                return date
            }
            for formatter in Self.rfc822Formatters {
                if let date = formatter.date(from: dateString) {
                    return date
                }
            }
        } else {
            for formatter in Self.rfc822Formatters {
                if let date = formatter.date(from: dateString) {
                    return date
                }
            }
            if let date = Self.iso8601FormatterStandard.date(from: dateString) {
                return date
            }
            if let date = Self.iso8601FormatterWithMillis.date(from: dateString) {
                return date
            }
        }
        return nil
    }
}
