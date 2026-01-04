import Foundation
import SwiftData

enum GoalType: String, Codable {
    case habit = "habit"
    case task = "task"
}

enum ProofType: String, Codable {
    case timer = "timer"
    case checkin = "checkin"
}

@Model
final class Goal {
    var id: UUID
    var title: String
    var type: GoalType
    var required: Bool
    var proofType: ProofType
    var minDurationSeconds: Int?
    var createdAt: Date
    var isArchived: Bool
    
    init(
        id: UUID = UUID(),
        title: String,
        type: GoalType,
        required: Bool,
        proofType: ProofType,
        minDurationSeconds: Int? = nil,
        createdAt: Date = Date(),
        isArchived: Bool = false
    ) {
        self.id = id
        self.title = title
        self.type = type
        self.required = required
        self.proofType = proofType
        self.minDurationSeconds = minDurationSeconds
        self.createdAt = createdAt
        self.isArchived = isArchived
    }
}

@Model
final class DailyGoalStatus {
    var id: UUID
    var date: Date
    var goalId: UUID
    var isCompleted: Bool
    var completedAt: Date?
    var proofPayload: String?
    
    init(
        id: UUID = UUID(),
        date: Date,
        goalId: UUID,
        isCompleted: Bool = false,
        completedAt: Date? = nil,
        proofPayload: String? = nil
    ) {
        self.id = id
        self.date = date
        self.goalId = goalId
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.proofPayload = proofPayload
    }
}

@Model
final class DaySummary {
    var date: Date
    var requiredCount: Int
    var completedRequiredCount: Int
    var unlockedAt: Date?
    
    init(
        date: Date,
        requiredCount: Int,
        completedRequiredCount: Int,
        unlockedAt: Date? = nil
    ) {
        self.date = date
        self.requiredCount = requiredCount
        self.completedRequiredCount = completedRequiredCount
        self.unlockedAt = unlockedAt
    }
}

@Model
final class AppState {
    var lastResetDate: Date
    var lockState: String // "locked" | "unlocked"
    var currentStreak: Int
    var longestStreak: Int
    var dayBoundaryHour: Int // 4 AM default
    
    init(
        lastResetDate: Date = Date().startOfDay(),
        lockState: String = "locked",
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        dayBoundaryHour: Int = 4
    ) {
        self.lastResetDate = lastResetDate
        self.lockState = lockState
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.dayBoundaryHour = dayBoundaryHour
    }
}
