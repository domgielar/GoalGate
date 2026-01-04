import SwiftUI
import SwiftData

@main
struct GoalGateApp: App {
    let modelContainer: ModelContainer
    
    init() {
        let schema = Schema([
            Goal.self,
            DailyGoalStatus.self,
            DaySummary.self,
            AppState.self
        ])
        
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            LockScreen()
                .modelContainer(modelContainer)
        }
    }
}
