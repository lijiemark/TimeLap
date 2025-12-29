//
//  OpenAppIntent.swift
//  TimeLap
//

import Foundation
import AppIntents

struct OpenAppIntent: AppIntent {
    static var title: LocalizedStringResource = "Open TimeLap"
    static var description = IntentDescription("Opens the TimeLap app")
    static var openAppWhenRun: Bool = true
    
    func perform() async throws -> some IntentResult {
        // Opening the app is handled by openAppWhenRun = true
        return .result()
    }
}

