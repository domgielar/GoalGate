import SwiftUI
import SwiftData

struct LockScreen: View {
    @Environment(\.modelContext) var modelContext
    @Query var appState: [AppState]
    @Query var goals: [Goal]
    @Query var dailyStatuses: [DailyGoalStatus]
    
    @State private var selectedGoal: Goal?
    @State private var showAddGoal = false
    
    var currentAppState: AppState? {
        appState.first
    }
    
    var today: Date {
        Date().startOfDay()
    }
    
    var requiredGoals: [Goal] {
        goals.filter { $0.required && !$0.isArchived }
    }
    
    var todayStatuses: [DailyGoalStatus] {
        dailyStatuses.filter { 
            Calendar.current.isDate($0.date, inSameDayAs: Date())
        }
    }
    
    var remainingGoals: [Goal] {
        requiredGoals.filter { goal in
            let status = todayStatuses.first { $0.goalId == goal.id }
            return status?.isCompleted == false
        }
    }
    
    var completionCount: Int {
        let today = Date()
        return dailyStatuses.filter { status in
            Calendar.current.isDate(status.date, inSameDayAs: today) && status.isCompleted
        }.count
    }
    
    var isLocked: Bool {
        currentAppState?.lockState == "locked"
    }
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.black,
                    Color(UIColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1))
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 8) {
                    if isLocked {
                        Text("LOCKED")
                            .font(.system(size: 48, weight: .black, design: .default))
                            .foregroundColor(.red)
                            .letterSpacing(-2)
                    } else {
                        VStack(spacing: 4) {
                            Text("🔓 UNLOCKED")
                                .font(.system(size: 36, weight: .black, design: .default))
                                .foregroundColor(.green)
                            Text("Lock returns tomorrow at 4:00 AM")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.gray)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
                .background(Color(UIColor(red: 0.05, green: 0.05, blue: 0.1, alpha: 1)))
                
                // Progress
                VStack(spacing: 16) {
                    HStack {
                        Text("Daily Progress")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                        Spacer()
                        Text("\(completionCount) / \(requiredGoals.count)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    
                    ProgressView(value: Float(completionCount), total: Float(requiredGoals.count))
                        .tint(.cyan)
                }
                .padding(16)
                .background(Color(UIColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1)))
                .cornerRadius(12)
                .padding(16)
                
                // Goal List
                if isLocked {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Remaining Goals")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                            .padding(.horizontal, 16)
                        
                        ScrollView {
                            VStack(spacing: 8) {
                                ForEach(remainingGoals) { goal in
                                    GoalListRow(goal: goal, onTap: { selectedGoal = goal })
                                }
                            }
                            .padding(16)
                        }
                    }
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Completed Today")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                            .padding(.horizontal, 16)
                        
                        ScrollView {
                            VStack(spacing: 8) {
                                ForEach(requiredGoals) { goal in
                                    let status = todayStatuses.first { $0.goalId == goal.id }
                                    if status?.isCompleted == true {
                                        CompletedGoalRow(goal: goal, status: status!)
                                    }
                                }
                            }
                            .padding(16)
                        }
                    }
                }
                
                Spacer()
                
                // Action Buttons
                VStack(spacing: 8) {
                    Button(action: { showAddGoal = true }) {
                        HStack {
                            Image(systemName: "plus")
                            Text("Add Goal")
                        }
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(Color(UIColor(red: 0.2, green: 0.2, blue: 0.25, alpha: 1)))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    
                    NavigationLink(destination: HistoryScreen()) {
                        HStack {
                            Image(systemName: "calendar")
                            Text("History & Streaks")
                        }
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(Color(UIColor(red: 0.2, green: 0.2, blue: 0.25, alpha: 1)))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding(16)
            }
        }
        .sheet(item: $selectedGoal) { goal in
            ProofOfWorkSheet(goal: goal)
        }
        .sheet(isPresented: $showAddGoal) {
            AddGoalSheet()
        }
        .onAppear {
            Task {
                try await handleDailyReset()
            }
        }
    }
    
    private func handleDailyReset() async throws {
        guard let appState = currentAppState else { return }
        
        if AppStateManager.shouldResetDaily(currentState: appState) {
            try AppStateManager.resetDailyGoals(
                modelContext: modelContext,
                goals: goals,
                appState: appState
            )
        }
    }
}

struct GoalListRow: View {
    let goal: Goal
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 8) {
                        Label(goal.proofType.rawValue.capitalized, systemImage: goal.proofType == .timer ? "timer" : "checkmark.circle")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.gray)
                        
                        if goal.proofType == .timer, let duration = goal.minDurationSeconds {
                            Label("\(duration)s", systemImage: "hourglass")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundColor(.gray)
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
            .padding(12)
            .background(Color(UIColor(red: 0.15, green: 0.15, blue: 0.2, alpha: 1)))
            .cornerRadius(10)
        }
    }
}

struct CompletedGoalRow: View {
    let goal: Goal
    let status: DailyGoalStatus
    
    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.system(size: 18))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(goal.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                if let completedAt = status.completedAt {
                    Text("Completed at \(completedAt.formatted(date: .omitted, time: .shortened))")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color(UIColor(red: 0.15, green: 0.25, blue: 0.2, alpha: 1)))
        .cornerRadius(10)
    }
}

#Preview {
    LockScreen()
        .modelContainer(for: Goal.self, inMemory: true)
}
