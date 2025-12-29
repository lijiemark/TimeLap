//
//  TimeLapApp.swift
//  TimeLap
//
//  Created by Lijie Xie on 12/26/25.
//

import SwiftUI
import SwiftData
import AppIntents

@main
struct TimeLapApp: App {
    static var shared: TimeLapApp!
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Activity.self,
            TimeSession.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    @MainActor
    var modelContext: ModelContext {
        sharedModelContainer.mainContext
    }

    init() {
        TimeLapApp.shared = self
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
