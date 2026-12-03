import Foundation
import Combine
import SwiftData
import WidgetKit
#if os(macOS)
import AppKit
#elseif os(iOS)
import BackgroundTasks
#endif

@MainActor
public final class BackgroundFeedScheduler: ObservableObject {
    public static let shared = BackgroundFeedScheduler()

    #if os(iOS)
    /// Identifier registered in Info.plist under BGTaskSchedulerPermittedIdentifiers
    public static let backgroundTaskIdentifier = "io.github.zaryob.sift.refresh"
    #endif

    #if os(macOS)
    private var macActivityScheduler: NSBackgroundActivityScheduler?
    private var wakeObserver: NSObjectProtocol?
    #endif

    private var timerTask: Task<Void, Never>?
    private let refreshService = FeedRefreshService.shared

    @Published public var refreshIntervalMinutes: Int {
        didSet {
            UserDefaults.standard.set(refreshIntervalMinutes, forKey: "feedRefreshIntervalMinutes")
            scheduleNextRefresh()
        }
    }

    private init() {
        let stored = (UserDefaults.standard.object(forKey: "feedRefreshIntervalMinutes") as? Int) ?? 15
        self.refreshIntervalMinutes = max(0, stored)
        #if os(macOS)
        observeSystemWake()
        #endif
        scheduleNextRefresh()
    }

    public func syncOnLaunch() {
        print("[BackgroundFeedScheduler] Synchronizing background timers and activity scheduler on launch...")
        scheduleNextRefresh()
    }

    /// Schedules periodic feed refreshes across platforms using sandbox-compliant APIs.
    /// - On macOS: Runs in-process timer + wake catch-up + nonisolated NSBackgroundActivityScheduler.
    /// - On iOS: Runs in-process timer while active, plus BGAppRefreshTask when backgrounded/terminated.
    public func scheduleNextRefresh() {
        timerTask?.cancel()
        timerTask = nil

        guard refreshIntervalMinutes > 0 else {
            #if os(macOS)
            macActivityScheduler?.invalidate()
            macActivityScheduler = nil
            #elseif os(iOS)
            BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: Self.backgroundTaskIdentifier)
            #endif
            return
        }

        let interval = TimeInterval(refreshIntervalMinutes * 60)

        // 1. In-process timer for when app is open or running in MenuBar
        let service = refreshService
        timerTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
                if Task.isCancelled { break }
                guard Self.shouldRunScheduledRefresh(minimumElapsed: interval * 0.5) else { continue }
                print("[BackgroundFeedScheduler] Executing periodic feed refresh...")
                await Self.runProtectedRefresh(service: service, isBackground: Self.isRunningWindowless)
            }
        }

        #if os(macOS)
        // 2. Sandboxed native macOS scheduler (nonisolated callback so background queue never traps MainActor)
        macActivityScheduler?.invalidate()
        macActivityScheduler = Self.makeMacActivityScheduler(interval: interval, service: service)
        #elseif os(iOS)
        // 2. Ensure iOS always has an active BGAppRefreshTaskRequest queued immediately
        scheduleAppRefresh()
        #endif
    }

    nonisolated private static func shouldRunScheduledRefresh(minimumElapsed: TimeInterval) -> Bool {
        guard let last = UserDefaults.standard.object(forKey: FeedRefreshService.lastRefreshDateKey) as? Date else {
            return true
        }
        return Date().timeIntervalSince(last) >= minimumElapsed
    }

    private static var isRunningWindowless: Bool {
        #if os(macOS)
        return !NSApp.windows.contains(where: { $0.isVisible && $0.canBecomeMain })
        #else
        return false
        #endif
    }

    nonisolated private static func runProtectedRefresh(service: FeedRefreshService, isBackground: Bool) async {
        let activity = ProcessInfo.processInfo.beginActivity(
            options: .background,
            reason: "Periodic RSS feed refresh"
        )
        defer { ProcessInfo.processInfo.endActivity(activity) }
        await service.refreshAllFeeds(isBackground: isBackground)
    }

    #if os(macOS)
    private func observeSystemWake() {
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.refreshIntervalMinutes > 0 else { return }
                let interval = TimeInterval(self.refreshIntervalMinutes * 60)
                guard Self.shouldRunScheduledRefresh(minimumElapsed: interval) else { return }
                await Self.runProtectedRefresh(service: self.refreshService, isBackground: Self.isRunningWindowless)
            }
        }
    }

    nonisolated private static func makeMacActivityScheduler(
        interval: TimeInterval,
        service: FeedRefreshService
    ) -> NSBackgroundActivityScheduler {
        let scheduler = NSBackgroundActivityScheduler(identifier: "io.github.zaryob.sift.backgroundactivity")
        scheduler.repeats = true
        scheduler.interval = interval
        scheduler.tolerance = min(300, max(60, interval / 4))
        scheduler.qualityOfService = .default
        scheduler.schedule { completion in
            if scheduler.shouldDefer {
                completion(.deferred)
                return
            }
            guard Self.shouldRunScheduledRefresh(minimumElapsed: interval * 0.5) else {
                completion(.finished)
                return
            }
            Task {
                await Self.runProtectedRefresh(service: service, isBackground: true)
                completion(.finished)
            }
        }
        return scheduler
    }
    #endif

    #if os(iOS)
    /// Submits (or re-submits) a BGAppRefreshTaskRequest so iOS can wake the app to
    /// refresh feeds even while it's suspended or not running at all.
    public func scheduleAppRefresh() {
        guard refreshIntervalMinutes > 0 else {
            BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: Self.backgroundTaskIdentifier)
            return
        }
        let request = BGAppRefreshTaskRequest(identifier: Self.backgroundTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: TimeInterval(refreshIntervalMinutes * 60))
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("[BackgroundFeedScheduler] Failed to schedule BGAppRefreshTask: \(error)")
        }
    }

    /// Invoked by SwiftUI's `.backgroundTask(.appRefresh(identifier))` when iOS wakes the app.
    nonisolated public func performBackgroundRefresh() async {
        await MainActor.run {
            scheduleAppRefresh()
        }
        await FeedRefreshService.shared.refreshAllFeeds(isBackground: true)
    }
    #endif
}
