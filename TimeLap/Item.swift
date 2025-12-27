//
//  Item.swift
//  TimeLap
//
//  Created by Lijie Xie on 12/26/25.
//

import Foundation
import SwiftData

@Model
final class Activity {
    var name: String
    var createdAt: Date
    @Relationship(deleteRule: .cascade) var sessions: [TimeSession]?
    
    init(name: String) {
        self.name = name
        self.createdAt = Date()
        self.sessions = []
    }
}

@Model
final class TimeSession {
    var activity: Activity?
    var startTime: Date
    var endTime: Date?
    
    var duration: TimeInterval {
        let end = endTime ?? Date()
        return end.timeIntervalSince(startTime)
    }
    
    var isActive: Bool {
        return endTime == nil
    }
    
    init(activity: Activity, startTime: Date = Date()) {
        self.activity = activity
        self.startTime = startTime
        self.endTime = nil
    }
}
