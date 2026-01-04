import SwiftUI
import SwiftData

struct HistoryScreen: View {
    @Environment(\.modelContext) var modelContext
    @Query(sort: \DaySummary.date, order: .reverse) var daySummaries: [DaySummary]
    @Query var appState: [AppState]
    
    var currentAppState: AppState? {
        appState.first
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Streak Display
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Current Streak")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.gray)
                            Text("\(currentAppState?.currentStreak ?? 0) days")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.cyan)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Longest Streak")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.gray)
                            Text("\(currentAppState?.longestStreak ?? 0) days")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.green)
                        }
                        
                        Spacer()
                    }
                }
                .padding(16)
                .background(Color(UIColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1)))
                .cornerRadius(12)
                .padding(16)
                
                // History
                VStack(alignment: .leading, spacing: 8) {
                    Text("Last 14 Days")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.gray)
                        .padding(.horizontal, 16)
                    
                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(Array(daySummaries.prefix(14)), id: \.date) { summary in
                                DayHistoryRow(summary: summary)
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle("Streaks & History")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct DayHistoryRow: View {
    let summary: DaySummary
    
    var isComplete: Bool {
        summary.completedRequiredCount == summary.requiredCount && summary.unlockedAt != nil
    }
    
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: summary.date)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(dateString)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                
                HStack(spacing: 8) {
                    if isComplete {
                        Label("Completed", systemImage: "checkmark.circle.fill")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.green)
                    } else {
                        Label("Incomplete", systemImage: "circle")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.gray)
                    }
                    
                    Text("\(summary.completedRequiredCount) / \(summary.requiredCount)")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            Image(systemName: isComplete ? "checkmark" : "xmark")
                .foregroundColor(isComplete ? .green : .red)
                .font(.system(size: 16, weight: .semibold))
        }
        .padding(12)
        .background(Color(UIColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1)))
        .cornerRadius(10)
    }
}

#Preview {
    HistoryScreen()
        .modelContainer(for: DaySummary.self, inMemory: true)
}
