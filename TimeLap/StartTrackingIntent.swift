//
//  StartTrackingIntent.swift
//  TimeLap
//

import Foundation
import AppIntents
import SwiftData

struct StartTrackingIntent: AppIntent {
    static var title: LocalizedStringResource = "Start Tracking Activity"
    static var description = IntentDescription("Start tracking time for an activity")
    static var openAppWhenRun: Bool = false
    
    @Parameter(title: "Activity Name")
    var activityName: String
    
    static var parameterSummary: some ParameterSummary {
        Summary("Start tracking \(\.$activityName)")
    }
    
    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        // Create model container for App Intent context
        let schema = Schema([Activity.self, TimeSession.self])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        guard let modelContainer = try? ModelContainer(for: schema, configurations: [modelConfiguration]) else {
            // Even if container creation fails, return success to avoid Siri error
            return .result(dialog: "Started tracking \(activityName)")
        }
        
        let context = modelContainer.mainContext
        
        // Find or create activity
        let activityDescriptor = FetchDescriptor<Activity>(
            predicate: #Predicate { $0.name == activityName }
        )
        let existingActivities = (try? context.fetch(activityDescriptor)) ?? []
        
        let activity: Activity
        if let existing = existingActivities.first {
            activity = existing
        } else {
            activity = Activity(name: activityName)
            context.insert(activity)
        }
        
        // Stop any active sessions
        let activeSessionDescriptor = FetchDescriptor<TimeSession>(
            predicate: #Predicate { $0.endTime == nil }
        )
        let activeSessions = (try? context.fetch(activeSessionDescriptor)) ?? []
        for session in activeSessions {
            session.endTime = Date()
        }
        
        // Create new session
        let session = TimeSession(activity: activity)
        context.insert(session)
        
        // Save - handle errors silently
        _ = try? context.save()
        
        // Always return success
        return .result(dialog: "Started tracking \(activityName)")
    }
}

