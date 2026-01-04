import SwiftUI
import SwiftData

struct AddGoalSheet: View {
    @Environment(\.modelContext) var modelContext
    @Environment(\.dismiss) var dismiss
    
    @State private var title = ""
    @State private var type: GoalType = .habit
    @State private var required = true
    @State private var proofType: ProofType = .timer
    @State private var minDurationSeconds = 300
    
    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Goal Details") {
                    TextField("Goal Title", text: $title)
                    
                    Picker("Type", selection: $type) {
                        Text("Daily Habit").tag(GoalType.habit)
                        Text("Daily Task").tag(GoalType.task)
                    }
                    
                    Toggle("Required", isOn: $required)
                }
                
                Section("Proof of Completion") {
                    Picker("Proof Method", selection: $proofType) {
                        Text("Timer").tag(ProofType.timer)
                        Text("Check-In").tag(ProofType.checkin)
                    }
                    
                    if proofType == .timer {
                        Stepper("Duration: \(minDurationSeconds)s", value: $minDurationSeconds, in: 60...3600, step: 60)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addGoal()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
    
    private func addGoal() {
        let newGoal = Goal(
            title: title.trimmingCharacters(in: .whitespaces),
            type: type,
            required: required,
            proofType: proofType,
            minDurationSeconds: proofType == .timer ? minDurationSeconds : nil
        )
        
        modelContext.insert(newGoal)
        try? modelContext.save()
        
        dismiss()
    }
}

#Preview {
    AddGoalSheet()
        .modelContainer(for: Goal.self, inMemory: true)
}
