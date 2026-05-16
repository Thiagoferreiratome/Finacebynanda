import Foundation

struct SavingsGoal: Identifiable, Codable {
    var id = UUID()
    var name: String
    var description: String
    var targetAmount: Double
    var currentSaved: Double
    var emoji: String
    var createdAt: Date = Date()

    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(currentSaved / targetAmount, 1.0)
    }

    var remaining: Double {
        max(targetAmount - currentSaved, 0)
    }

    var isCompleted: Bool {
        currentSaved >= targetAmount
    }
}
