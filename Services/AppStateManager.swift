import Foundation
import SwiftData

let calendar = Calendar.current

class AppStateManager {
    @MainActor
    static func getOrCreateAppState(modelContext: ModelContext) throws -> AppState {
        let descriptor = FetchDescriptor<AppState>()
        let existing = try modelContext.fetch(descriptor)
        
        if let appState = existing.first {
            return appState
        }
        
        let newState = AppState()
        modelContext.insert(newState)
        try modelContext.save()
        return newState
    }
    
    @MainActor
    static func shouldResetDaily(currentState: AppState, dayBoundaryHour: Int = 4) -> Bool {
        let calendar = Calendar.current
        let now = Date()
        
        // Get the boundary time for today and last reset
        var todayBoundary = calendar.date(bySettingHour: dayBoundaryHour, minute: 0, second: 0, of: now) ?? now
        
        // If it's before the boundary, use yesterday's boundary
        if now < todayBoundary {
            todayBoundary = calendar.date(byAdding: .day, value: -1, to: todayBoundary) ?? now
        }
        
        // Check if last reset was before today's boundary
        return currentState.lastResetDate < todayBoundary
    }
    
    @MainActor
    static func resetDailyGoals(
        modelContext: ModelContext,
        goals: [Goal],
        appState: AppState
    ) throws {
        // Get or create today's summary
        let today = Date().startOfDay()
        let descriptor = FetchDescriptor<DaySummary>(
            predicate: #Predicate { calendar.isDate($0.date, inSameDayAs: Date()) }
        )
        
        let existingSummary = try modelContext.fetch(descriptor).first
        let requiredCount = goals.filter { $0.required && !$0.isArchived }.count
        
        let daySummary = existingSummary ?? DaySummary(
            date: today,
            requiredCount: requiredCount,
            completedRequiredCount: 0
        )
        
        if existingSummary == nil {
            modelContext.insert(daySummary)
        }
        
        // Create daily status entries for all active goals
        for goal in goals where !goal.isArchived {
            let statusDescriptor = FetchDescriptor<DailyGoalStatus>(
                predicate: #Predicate { 
                    calendar.isDate($0.date, inSameDayAs: Date()) && $0.goalId == goal.id
                }
            )
            
            if try modelContext.fetch(statusDescriptor).isEmpty {
                let status = DailyGoalStatus(
                    date: today,
                    goalId: goal.id,
                    isCompleted: false
                )
                modelContext.insert(status)
            }
        }
        
        // Update app state
        appState.lockState = "locked"
        appState.lastResetDate = Date()
        
        try modelContext.save()
    }
    
    @MainActor
    static func completeGoal(
        goalId: UUID,
        proofPayload: String,
        modelContext: ModelContext,
        appState: AppState,
        goals: [Goal]
    ) throws {
        let today = Date().startOfDay()
        let descriptor = FetchDescriptor<DailyGoalStatus>(
            predicate: #Predicate { 
                calendar.isDate($0.date, inSameDayAs: Date()) && $0.goalId == goalId
            }
        )
        
        var status = try modelContext.fetch(descriptor).first
        
        if status == nil {
            status = DailyGoalStatus(date: today, goalId: goalId)
            modelContext.insert(status!)
        }
        
        status?.isCompleted = true
        status?.completedAt = Date()
        status?.proofPayload = proofPayload
        
        // Check if all required goals are complete
        let allComplete = try checkAllRequiredComplete(
            modelContext: modelContext,
            today: today,
            goals: goals
        )
        
        if allComplete {
            appState.lockState = "unlocked"
            
            // Update day summary
            let summaryDescriptor = FetchDescriptor<DaySummary>(
                predicate: #Predicate { calendar.isDate($0.date, inSameDayAs: Date()) }
            )
            if let summary = try modelContext.fetch(summaryDescriptor).first {
                summary.unlockedAt = Date()
            }
            
            // Update streak
            try updateStreak(modelContext: modelContext, appState: appState)
        }
        
        try modelContext.save()
    }
    
    @MainActor
    static func checkAllRequiredComplete(
        modelContext: ModelContext,
        today: Date,
        goals: [Goal]
    ) throws -> Bool {
        let requiredGoals = goals.filter { $0.required && !$0.isArchived }
        
        for goal in requiredGoals {
            let descriptor = FetchDescriptor<DailyGoalStatus>(
                predicate: #Predicate { 
                    calendar.isDate($0.date, inSameDayAs: Date()) && $0.goalId == goal.id && $0.isCompleted
                }
            )
            let completed = try modelContext.fetch(descriptor)
            if completed.isEmpty {
                return false
            }
        }
        
        return true
    }
    
    @MainActor
    static func updateStreak(modelContext: ModelContext, appState: AppState) throws {
        var streak = 0
        var checkDate = Date().startOfDay()
        
        while true {
            let descriptor = FetchDescriptor<DaySummary>(
                predicate: #Predicate { 
                    calendar.isDate($0.date, inSameDayAs: checkDate) && $0.unlockedAt != nil
                }
            )
            
            let results = try modelContext.fetch(descriptor)
            if results.isEmpty {
                break
            }
            
            streak += 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        }
        
        appState.currentStreak = streak
        if streak > appState.longestStreak {
            appState.longestStreak = streak
        }
        
        try modelContext.save()
    }
}
