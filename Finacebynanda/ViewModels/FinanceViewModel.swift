import Foundation
import SwiftUI

@Observable
class FinanceViewModel {
    var salary: Double = 0
    var expenses: [Expense] = []
    var savingsGoals: [SavingsGoal] = []

    private let salaryKey = "salary_v1"
    private let expensesKey = "expenses_v1"
    private let goalsKey = "goals_v1"

    init() {
        loadData()
    }

    // MARK: - Computed Properties

    var totalFixedExpenses: Double {
        expenses.filter { $0.type == .fixed && $0.isActive }.reduce(0) { $0 + $1.amount }
    }

    var totalPeriodicExpenses: Double {
        expenses.filter { $0.type == .periodic && $0.isActive }.reduce(0) { $0 + $1.amount }
    }

    var totalExpenses: Double {
        totalFixedExpenses + totalPeriodicExpenses
    }

    var availableAmount: Double {
        salary - totalExpenses
    }

    var expensePercentage: Double {
        guard salary > 0 else { return 0 }
        return min((totalExpenses / salary) * 100, 100)
    }

    var expensesByCategory: [(category: ExpenseCategory, amount: Double, percentage: Double)] {
        var grouped: [ExpenseCategory: Double] = [:]
        for expense in expenses where expense.isActive {
            grouped[expense.category, default: 0] += expense.amount
        }
        let total = grouped.values.reduce(0, +)
        return grouped.map { category, amount in
            let pct = total > 0 ? (amount / total) * 100 : 0
            return (category: category, amount: amount, percentage: pct)
        }.sorted { $0.amount > $1.amount }
    }

    var fixedExpenses: [Expense] { expenses.filter { $0.type == .fixed } }
    var periodicExpenses: [Expense] { expenses.filter { $0.type == .periodic } }

    // MARK: - Expense Operations

    func addExpense(_ expense: Expense) {
        expenses.append(expense)
        saveData()
    }

    func deleteExpense(_ expense: Expense) {
        expenses.removeAll { $0.id == expense.id }
        saveData()
    }

    func toggleExpense(_ expense: Expense) {
        guard let index = expenses.firstIndex(where: { $0.id == expense.id }) else { return }
        expenses[index].isActive.toggle()
        saveData()
    }

    // MARK: - Goal Operations

    func addGoal(_ goal: SavingsGoal) {
        savingsGoals.append(goal)
        saveData()
    }

    func updateGoal(_ goal: SavingsGoal) {
        guard let index = savingsGoals.firstIndex(where: { $0.id == goal.id }) else { return }
        savingsGoals[index] = goal
        saveData()
    }

    func deleteGoal(_ goal: SavingsGoal) {
        savingsGoals.removeAll { $0.id == goal.id }
        saveData()
    }

    // MARK: - Simulation

    func monthsToReachGoal(remaining: Double, monthlyContribution: Double) -> Int {
        guard monthlyContribution > 0, remaining > 0 else { return 0 }
        return Int(ceil(remaining / monthlyContribution))
    }

    func projectedDate(months: Int) -> Date {
        Calendar.current.date(byAdding: .month, value: months, to: Date()) ?? Date()
    }

    func monthlyContributionNeeded(remaining: Double, targetMonths: Int) -> Double {
        guard targetMonths > 0 else { return remaining }
        return remaining / Double(targetMonths)
    }

    // MARK: - Salary

    func updateSalary(_ amount: Double) {
        salary = amount
        saveData()
    }

    func clearAllData() {
        salary = 0
        expenses = []
        savingsGoals = []
        saveData()
    }

    // MARK: - Persistence

    private func saveData() {
        UserDefaults.standard.set(salary, forKey: salaryKey)
        if let data = try? JSONEncoder().encode(expenses) {
            UserDefaults.standard.set(data, forKey: expensesKey)
        }
        if let data = try? JSONEncoder().encode(savingsGoals) {
            UserDefaults.standard.set(data, forKey: goalsKey)
        }
    }

    private func loadData() {
        salary = UserDefaults.standard.double(forKey: salaryKey)
        if let data = UserDefaults.standard.data(forKey: expensesKey),
           let decoded = try? JSONDecoder().decode([Expense].self, from: data) {
            expenses = decoded
        }
        if let data = UserDefaults.standard.data(forKey: goalsKey),
           let decoded = try? JSONDecoder().decode([SavingsGoal].self, from: data) {
            savingsGoals = decoded
        }
    }
}

// MARK: - Helpers

extension Double {
    func parseAmount(_ text: String) -> Double? {
        let cleaned = text
            .replacingOccurrences(of: "R$", with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ".", with: "")
            .replacingOccurrences(of: ",", with: ".")
        return Double(cleaned)
    }
}
