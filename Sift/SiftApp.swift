import SwiftUI
import SwiftData
import WidgetKit
#if os(macOS)
import AppKit
#endif

extension Notification.Name {
    public static let siftHandleDeepLink = Notification.Name("siftHandleDeepLink")
    public static let siftNewFeed = Notification.Name("siftNewFeed")
    public static let siftRefreshFeeds = Notification.Name("siftRefreshFeeds")
    public static let siftOpenBriefing = Notification.Name("siftOpenBriefing")
}

#if os(macOS)
final class AppDelegate: NSObject, NSApplicationDelegate {
    public static var pendingURL: URL?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        // Register notification delegate immediately at app startup
        _ = NotificationManager.shared
        if UserDefaults.standard.bool(forKey: "hasCompletedOnboarding") {
            NotificationManager.shared.requestAuthorization()
        }

        // Synchronize background feed scheduler
        BackgroundFeedScheduler.shared.syncOnLaunch()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Keep running in the background when the window is closed
        return false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        WindowActionTarget.shared.showMainWindow()
        return true
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        WindowActionTarget.shared.showMainWindow()
        for url in urls {
            AppDelegate.pendingURL = url
            NotificationCenter.default.post(name: .siftHandleDeepLink, object: url)
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        try? PersistenceController.shared.container.mainContext.save()
    }
}
#endif

@main
struct SiftApp: App {
    #if os(macOS)
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    #else
    @Environment(\.scenePhase) private var scenePhase
    #endif
    @StateObject private var backgroundScheduler = BackgroundFeedScheduler.shared

    init() {
        #if os(macOS)
        if CommandLine.arguments.contains("--background-refresh") {
            Task {
                await FeedRefreshService.shared.refreshAllFeeds(isBackground: true)
                exit(0)
            }
        }
        #else
        _ = NotificationManager.shared
        if UserDefaults.standard.bool(forKey: "hasCompletedOnboarding") {
            NotificationManager.shared.requestAuthorization()
        }
        #endif
    }

    var body: some Scene {
        #if os(macOS)
        Window("Sift", id: "main") {
            ContentView()
                .tint(Color.siftAccent)
        }
        .modelContainer(PersistenceController.shared.container)
        .defaultSize(width: 1100, height: 720)
        .windowResizability(.contentSize)
        .windowToolbarStyle(.unified)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Feed…") {
                    WindowActionTarget.shared.showMainWindow()
                    NotificationCenter.default.post(name: .siftNewFeed, object: nil)
                }
                .keyboardShortcut("n", modifiers: .command)

                Button("Refresh All Feeds") {
                    NotificationCenter.default.post(name: .siftRefreshFeeds, object: nil)
                }
                .keyboardShortcut("r", modifiers: .command)

                Divider()

                Button("Daily Briefing") {
                    WindowActionTarget.shared.showMainWindow()
                    NotificationCenter.default.post(name: .siftOpenBriefing, object: nil)
                }
                .keyboardShortcut("b", modifiers: [.command, .shift])
            }
        }

        Settings {
            SettingsView()
                .tint(Color.siftAccent)
                .modelContainer(PersistenceController.shared.container)
        }

        MenuBarExtra {
            MenuBarExtraView()
                .tint(Color.siftAccent)
                .modelContainer(PersistenceController.shared.container)
        } label: {
            Image("MenuBarIcon")
        }
        #else
        WindowGroup {
            ContentView()
                .tint(Color.siftAccent)
                .task {
                    BackgroundFeedScheduler.shared.syncOnLaunch()
                }
        }
        .modelContainer(PersistenceController.shared.container)
        .backgroundTask(.appRefresh(BackgroundFeedScheduler.backgroundTaskIdentifier)) {
            await BackgroundFeedScheduler.shared.performBackgroundRefresh()
        }
        .onChange(of: scenePhase) { _, newPhase in
            // SwiftUI registers the task when it installs the scene.
            if newPhase == .background {
                BackgroundFeedScheduler.shared.scheduleAppRefresh()
            }
        }
        #endif
    }
}
