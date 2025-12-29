//
//  AppShortcuts.swift
//  TimeLap
//

import AppIntents

struct TimeLapShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        return [
            AppShortcut(
                intent: StartTrackingIntent(),
                phrases: [
                    "Tell \(.applicationName) I just started \(\.$activityName)",
                    "Tell \(.applicationName) I started \(\.$activityName)",
                    "Start tracking \(\.$activityName) in \(.applicationName)",
                    "TimeLap start tracking \(\.$activityName)",
                    "Start \(\.$activityName) in TimeLap"
                ],
                shortTitle: "Start Tracking",
                systemImageName: "play.circle.fill"
            ),
            
            AppShortcut(
                intent: StopTrackingIntent(),
                phrases: [
                    "Tell \(.applicationName) I just stopped \(\.$activityName)",
                    "Tell \(.applicationName) I stopped \(\.$activityName)",
                    "Stop tracking \(\.$activityName) in \(.applicationName)",
                    "TimeLap stop tracking \(\.$activityName)",
                    "Stop \(\.$activityName) in TimeLap"
                ],
                shortTitle: "Stop Tracking",
                systemImageName: "stop.circle.fill"
            ),
            
            AppShortcut(
                intent: OpenAppIntent(),
                phrases: [
                    "Open \(.applicationName)",
                    "Launch \(.applicationName)",
                    "Open TimeLap"
                ],
                shortTitle: "Open TimeLap",
                systemImageName: "app.badge"
            )
        ]
    }
    
    static var shortcutTileColor: ShortcutTileColor = .blue
}

