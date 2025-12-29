//
//  ContentView.swift
//  TimeLap
//
//  Created by Lijie Xie on 12/26/25.
//

import SwiftUI
import SwiftData
import UIKit

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Activity.name) private var activities: [Activity]
    @Query(
        filter: #Predicate<TimeSession> { $0.endTime == nil },
        sort: \TimeSession.startTime,
        order: .reverse
    ) private var activeSessions: [TimeSession]
    
    @StateObject private var trackingManager = TimeTrackingManager()
    @State private var showingAddActivity = false
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Active Tracking Tab
            NavigationView {
                VStack {
                    if activeSessions.isEmpty {
                        VStack(spacing: 20) {
                            Image(systemName: "clock.badge.questionmark")
                                .font(.system(size: 60))
                                .foregroundColor(.gray)
                            Text("No active tracking")
                                .font(.title2)
                                .foregroundColor(.secondary)
                            Text("Start tracking an activity to begin")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                    } else {
                        List {
                            ForEach(activeSessions) { session in
                                ActiveSessionRow(session: session)
                            }
                        }
                    }
                }
                .navigationTitle("TimeLap")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showingAddActivity = true }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                    }
                }
                .sheet(isPresented: $showingAddActivity) {
                    AddActivityView()
                }
            }
            .tabItem {
                Label("Active", systemImage: "play.circle.fill")
            }
            .tag(0)
            
            // Activities Tab
            NavigationView {
                ActivitiesListView(activities: activities, activeSessions: activeSessions)
                    .navigationTitle("Activities")
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button(action: { showingAddActivity = true }) {
                                Image(systemName: "plus")
                            }
                        }
                    }
                    .sheet(isPresented: $showingAddActivity) {
                        AddActivityView()
                    }
            }
            .tabItem {
                Label("Activities", systemImage: "list.bullet")
            }
            .tag(1)
            
            // History Tab
            NavigationView {
                HistoryView()
            }
            .tabItem {
                Label("History", systemImage: "clock.arrow.circlepath")
            }
            .tag(2)
            
            // Settings/Info Tab
            NavigationView {
                SettingsView()
            }
            .tabItem {
                Label("Info", systemImage: "info.circle")
            }
            .tag(3)
        }
        .onAppear {
            trackingManager.setModelContext(modelContext)
        }
    }
}

struct ActiveSessionRow: View {
    let session: TimeSession
    @Environment(\.modelContext) private var modelContext
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.activity?.name ?? "Unknown")
                    .font(.headline)
                Text("Started: \(session.startTime, style: .time)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(formatDuration(elapsedTime))
                    .font(.title2)
                    .monospacedDigit()
                    .foregroundColor(.blue)
                Button("Stop") {
                    stopTracking()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
        }
        .padding(.vertical, 4)
        .onAppear {
            startTimer()
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    private func startTimer() {
        elapsedTime = session.duration
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            elapsedTime = session.duration
        }
    }
    
    private func stopTracking() {
        session.endTime = Date()
        try? modelContext.save()
        timer?.invalidate()
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) / 60 % 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
}

struct ActivitiesListView: View {
    let activities: [Activity]
    let activeSessions: [TimeSession]
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TimeSession.startTime, order: .reverse) private var allSessions: [TimeSession]
    
    var body: some View {
        List {
            ForEach(activities) { activity in
                ActivityRow(activity: activity, allSessions: allSessions, activeSessions: activeSessions)
            }
            .onDelete(perform: deleteActivities)
        }
    }
    
    private func deleteActivities(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(activities[index])
            }
        }
    }
}

struct ActivityRow: View {
    let activity: Activity
    let allSessions: [TimeSession]
    let activeSessions: [TimeSession]
    @Environment(\.modelContext) private var modelContext
    
    var totalTime: TimeInterval {
        let sessions = allSessions.filter { $0.activity?.id == activity.id }
        return sessions.reduce(0) { $0 + $1.duration }
    }
    
    var isActive: Bool {
        activeSessions.contains { $0.activity?.id == activity.id }
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(activity.name)
                    .font(.headline)
                Text(formatDuration(totalTime))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if isActive {
                Button("Stop") {
                    stopTracking()
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            } else {
                Button("Start") {
                    startTracking()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
    
    private func startTracking() {
        // Stop all active sessions first
        for session in activeSessions {
            session.endTime = Date()
        }
        
        // Start new session
        let newSession = TimeSession(activity: activity)
        modelContext.insert(newSession)
        try? modelContext.save()
    }
    
    private func stopTracking() {
        let sessionsToStop = activeSessions.filter { 
            $0.activity?.id == activity.id
        }
        for session in sessionsToStop {
            session.endTime = Date()
        }
        try? modelContext.save()
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) / 60 % 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

struct AddActivityView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var activityName = ""
    
    var body: some View {
        NavigationView {
            Form {
                TextField("Activity Name", text: $activityName)
                    .textInputAutocapitalization(.words)
            }
            .navigationTitle("New Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addActivity()
                    }
                    .disabled(activityName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
    
    private func addActivity() {
        let trimmedName = activityName.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }
        
        let activity = Activity(name: trimmedName)
        modelContext.insert(activity)
        try? modelContext.save()
        dismiss()
    }
}

struct HistoryView: View {
    @Query(sort: \TimeSession.startTime, order: .reverse) private var sessions: [TimeSession]
    
    var body: some View {
        List {
            ForEach(groupedSessions.keys.sorted(by: >), id: \.self) { date in
                Section(header: Text(date, style: .date)) {
                    ForEach(groupedSessions[date] ?? []) { session in
                        HistoryRow(session: session)
                    }
                }
            }
        }
        .navigationTitle("History")
    }
    
    private var groupedSessions: [Date: [TimeSession]] {
        Dictionary(grouping: sessions) { session in
            Calendar.current.startOfDay(for: session.startTime)
        }
    }
}

struct HistoryRow: View {
    let session: TimeSession
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.activity?.name ?? "Unknown")
                    .font(.headline)
                if let endTime = session.endTime {
                    Text("\(session.startTime, style: .time) - \(endTime, style: .time)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    Text("\(session.startTime, style: .time) - Active")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Text(formatDuration(session.duration))
                .font(.subheadline)
                .foregroundColor(.blue)
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) / 60 % 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

struct SettingsView: View {
    @Environment(\.openURL) private var openURL
    
    var body: some View {
        List {
            Section(header: Text("Siri Shortcuts")) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Set up Siri shortcuts to track time with your voice!")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Button(action: {
                        if let url = URL(string: "shortcuts://") {
                            openURL(url)
                        }
                    }) {
                        HStack {
                            Image(systemName: "mic.fill")
                                .font(.title2)
                            VStack(alignment: .leading) {
                                Text("Open Shortcuts App")
                                    .font(.headline)
                                Text("Tap + to add TimeLap shortcuts")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.vertical, 4)
            }
            
            Section(header: Text("How to Use")) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("1. Open the Shortcuts app")
                    Text("2. Tap the + button")
                    Text("3. Search for 'TimeLap'")
                    Text("4. Select 'Start Tracking' or 'Stop Tracking'")
                    Text("5. Fill in an activity name")
                    Text("6. Tap 'Add to Siri' to create a custom phrase")
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.vertical, 4)
            }
            
            Section(header: Text("Example Phrases")) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("• \"Hey Siri, tell TimeLap I just started working\"")
                    Text("• \"Hey Siri, tell TimeLap I just stopped working\"")
                    Text("• \"Hey Siri, start tracking editing in TimeLap\"")
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.vertical, 4)
            }
            
            Section(header: Text("Back Tap (Triple Tap)")) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Open TimeLap by triple-tapping the back of your iPhone!")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Button(action: {
                        if let url = URL(string: "App-Prefs:root=TOUCH") {
                            openURL(url)
                        } else if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    }) {
                        HStack {
                            Image(systemName: "hand.tap.fill")
                                .font(.title2)
                            VStack(alignment: .leading) {
                                Text("Open Settings")
                                    .font(.headline)
                                Text("Set up Back Tap to open TimeLap")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Setup Instructions:")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        Text("1. Open Shortcuts app and create a new shortcut")
                        Text("2. Add \"Open TimeLap\" action (search for TimeLap)")
                        Text("3. Save the shortcut")
                        Text("4. Go to Settings → Accessibility → Touch → Back Tap")
                        Text("5. Select \"Triple Tap\" and choose your shortcut")
                        Text("6. Triple tap the back of your iPhone to open TimeLap!")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
                }
                .padding(.vertical, 4)
            }
            
            Section(header: Text("About")) {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0")
                        .foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle("Info")
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Activity.self, TimeSession.self], inMemory: true)
}
