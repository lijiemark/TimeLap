//
//  AppShortcuts.swift
//  TimeLap
//

import AppIntents

struct TimeLapShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartTrackingIntent(),
            phrases: [
                "Tell \(.applicationName) I just started \(\.$activityName)",
                "Tell \(.applicationName) I started \(\.$activityName)",
                "Start tracking \(\.$activityName) in \(.applicationName)"
            ],
            shortTitle: "Start Tracking",
            systemImageName: "play.circle.fill"
        )
        
        AppShortcut(
            intent: StopTrackingIntent(),
            phrases: [
                "Tell \(.applicationName) I just stopped \(\.$activityName)",
                "Tell \(.applicationName) I stopped \(\.$activityName)",
                "Stop tracking \(\.$activityName) in \(.applicationName)"
            ],
            shortTitle: "Stop Tracking",
            systemImageName: "stop.circle.fill"
        )
    }
    
    static var shortcutTileColor: ShortcutTileColor = .blue
}

