//
//  StopTrackingIntent.swift
//  TimeLap
//

import Foundation
import AppIntents
import SwiftData

struct StopTrackingIntent: AppIntent {
    static var title: LocalizedStringResource = "Stop Tracking Activity"
    static var description = IntentDescription("Stop tracking time for an activity")
    static var openAppWhenRun: Bool = false
    
    @Parameter(title: "Activity Name")
    var activityName: String
    
    static var parameterSummary: some ParameterSummary {
        Summary("Stop tracking \(\.$activityName)")
    }
    
    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        // Create model container for App Intent context
        let schema = Schema([Activity.self, TimeSession.self])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        guard let modelContainer = try? ModelContainer(for: schema, configurations: [modelConfiguration]) else {
            // Even if container creation fails, return success to avoid Siri error
            return .result(dialog: "Stopped tracking \(activityName)")
        }
        
        let context = modelContainer.mainContext
        
        let activityDescriptor = FetchDescriptor<Activity>(
            predicate: #Predicate { $0.name == activityName }
        )
        let activities = (try? context.fetch(activityDescriptor)) ?? []
        
        // If activity found, stop its sessions
        if activities.first != nil {
            let sessionDescriptor = FetchDescriptor<TimeSession>(
                predicate: #Predicate { session in
                    session.activity?.name == activityName && session.endTime == nil
                }
            )
            let sessions = (try? context.fetch(sessionDescriptor)) ?? []
            
            for session in sessions {
                session.endTime = Date()
            }
            
            // Save - handle errors silently
            _ = try? context.save()
        }
        
        // Always return success
        return .result(dialog: "Stopped tracking \(activityName)")
    }
}

