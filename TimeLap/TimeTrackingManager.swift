//
//  TimeTrackingManager.swift
//  TimeLap
//

import Foundation
import SwiftData

@MainActor
class TimeTrackingManager: ObservableObject {
    @Published var activeSessions: [TimeSession] = []
    private var modelContext: ModelContext?
    
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        loadActiveSessions()
    }
    
    func loadActiveSessions() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<TimeSession>(
            predicate: #Predicate { $0.endTime == nil },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        activeSessions = (try? context.fetch(descriptor)) ?? []
    }
    
    func startTracking(activityName: String) throws {
        guard let context = modelContext else {
            throw TrackingError.noContext
        }
        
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
        stopAllActiveSessions()
        
        // Create new session
        let session = TimeSession(activity: activity)
        context.insert(session)
        
        try context.save()
        loadActiveSessions()
    }
    
    func stopTracking(activityName: String) throws {
        guard let context = modelContext else {
            throw TrackingError.noContext
        }
        
        let activityDescriptor = FetchDescriptor<Activity>(
            predicate: #Predicate { $0.name == activityName }
        )
        let activities = (try? context.fetch(activityDescriptor)) ?? []
        
        guard let activity = activities.first else {
            throw TrackingError.activityNotFound
        }
        
        let sessionDescriptor = FetchDescriptor<TimeSession>(
            predicate: #Predicate { session in
                session.activity?.name == activityName && session.endTime == nil
            }
        )
        let sessions = (try? context.fetch(sessionDescriptor)) ?? []
        
        for session in sessions {
            session.endTime = Date()
        }
        
        try context.save()
        loadActiveSessions()
    }
    
    func stopAllActiveSessions() {
        guard let context = modelContext else { return }
        for session in activeSessions {
            session.endTime = Date()
        }
        try? context.save()
        loadActiveSessions()
    }
    
    enum TrackingError: LocalizedError {
        case noContext
        case activityNotFound
        
        var errorDescription: String? {
            switch self {
            case .noContext:
                return "Model context not available"
            case .activityNotFound:
                return "Activity not found"
            }
        }
    }
}

