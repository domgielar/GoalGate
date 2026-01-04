import SwiftUI
import SwiftData

struct ProofOfWorkSheet: View {
    @Environment(\.modelContext) var modelContext
    @Environment(\.dismiss) var dismiss
    @Query var appState: [AppState]
    @Query var goals: [Goal]
    
    let goal: Goal
    
    @State private var selectedProofType: ProofType
    @State private var timerSeconds = 0
    @State private var isTimerRunning = false
    @State private var checkInText = ""
    
    init(goal: Goal) {
        self.goal = goal
        _selectedProofType = State(initialValue: goal.proofType)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Complete Goal")
                        .font(.system(size: 24, weight: .bold))
                    Text(goal.title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.cyan)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                
                // Content based on proof type
                if goal.proofType == .timer {
                    TimerProof(
                        goal: goal,
                        seconds: $timerSeconds,
                        isRunning: $isTimerRunning
                    )
                } else {
                    CheckInProof(text: $checkInText)
                }
                
                Spacer()
                
                // Submit Button
                Button(action: submitProof) {
                    Text("Complete Goal")
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(Color.cyan)
                        .foregroundColor(.black)
                        .font(.system(size: 16, weight: .semibold))
                        .cornerRadius(10)
                }
                .disabled(!isProofValid())
                .opacity(isProofValid() ? 1 : 0.5)
                .padding(16)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
    
    private func isProofValid() -> Bool {
        switch goal.proofType {
        case .timer:
            return timerSeconds >= (goal.minDurationSeconds ?? 0)
        case .checkin:
            return checkInText.count >= 40
        }
    }
    
    private func submitProof() {
        Task {
            let payload: String
            switch goal.proofType {
            case .timer:
                payload = "\(timerSeconds)s timer"
            case .checkin:
                payload = checkInText
            }
            
            try AppStateManager.completeGoal(
                goalId: goal.id,
                proofPayload: payload,
                modelContext: modelContext,
                appState: appState.first ?? AppState(),
                goals: goals
            )
            
            dismiss()
        }
    }
}

struct TimerProof: View {
    let goal: Goal
    @Binding var seconds: Int
    @Binding var isRunning: Bool
    
    @State private var timer: Timer?
    
    var minDuration: Int {
        goal.minDurationSeconds ?? 300
    }
    
    var isComplete: Bool {
        seconds >= minDuration
    }
    
    var body: some View {
        VStack(spacing: 24) {
            // Timer Display
            VStack(spacing: 8) {
                Text("Timer")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
                
                Text(timeString(seconds))
                    .font(.system(size: 72, weight: .bold, design: .monospaced))
                    .foregroundColor(isComplete ? .green : .white)
            }
            .frame(maxWidth: .infinity)
            .padding(32)
            .background(Color(UIColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1)))
            .cornerRadius(12)
            
            // Progress
            VStack(spacing: 8) {
                HStack {
                    Text("Required: \(minDuration)s")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.gray)
                    Spacer()
                    if isComplete {
                        Label("Complete", systemImage: "checkmark.circle.fill")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.green)
                    }
                }
                
                ProgressView(value: Float(seconds), total: Float(minDuration))
                    .tint(isComplete ? .green : .cyan)
            }
            
            // Controls
            HStack(spacing: 12) {
                Button(action: { isRunning.toggle(); setupTimer() }) {
                    HStack {
                        Image(systemName: isRunning ? "pause.fill" : "play.fill")
                        Text(isRunning ? "Pause" : "Start")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .background(Color.cyan)
                    .foregroundColor(.black)
                    .cornerRadius(10)
                }
                
                Button(action: resetTimer) {
                    Image(systemName: "arrow.clockwise")
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(Color(UIColor(red: 0.2, green: 0.2, blue: 0.25, alpha: 1)))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
        }
        .padding(16)
    }
    
    private func setupTimer() {
        if isRunning {
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                seconds += 1
            }
        } else {
            timer?.invalidate()
            timer = nil
        }
    }
    
    private func resetTimer() {
        timer?.invalidate()
        timer = nil
        seconds = 0
        isRunning = false
    }
    
    private func timeString(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, secs)
    }
}

struct CheckInProof: View {
    @Binding var text: String
    
    var characterCount: Int {
        text.count
    }
    
    var isValid: Bool {
        characterCount >= 40
    }
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Reflection Check-In (minimum 40 characters)")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            TextEditor(text: $text)
                .frame(minHeight: 200)
                .padding(12)
                .background(Color(UIColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1)))
                .cornerRadius(10)
                .foregroundColor(.white)
            
            HStack {
                Text("\(characterCount) / 40")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(isValid ? .green : .gray)
                
                Spacer()
                
                if isValid {
                    Label("Ready", systemImage: "checkmark.circle.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.green)
                }
            }
        }
        .padding(16)
    }
}

#Preview {
    let goal = Goal(
        title: "Morning Workout",
        type: .habit,
        required: true,
        proofType: .timer,
        minDurationSeconds: 1200
    )
    
    ProofOfWorkSheet(goal: goal)
        .modelContainer(for: Goal.self, inMemory: true)
}
