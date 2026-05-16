import Foundation
import SwiftUI

enum ExpenseType: String, Codable, CaseIterable, Identifiable {
    case fixed = "Fixa"
    case periodic = "Periódica"
    var id: String { rawValue }
}

enum ExpenseCategory: String, Codable, CaseIterable, Identifiable, Hashable {
    case housing = "Moradia"
    case food = "Alimentação"
    case transport = "Transporte"
    case health = "Saúde"
    case beauty = "Beleza"
    case education = "Educação"
    case entertainment = "Lazer"
    case clothing = "Roupas"
    case subscriptions = "Assinaturas"
    case other = "Outros"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .housing: return "house.fill"
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .health: return "heart.fill"
        case .beauty: return "sparkles"
        case .education: return "book.fill"
        case .entertainment: return "tv.fill"
        case .clothing: return "tshirt.fill"
        case .subscriptions: return "repeat.circle.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .housing: return Color(hex: "#3B82F6")
        case .food: return Color(hex: "#F97316")
        case .transport: return Color(hex: "#22C55E")
        case .health: return Color(hex: "#EF4444")
        case .beauty: return Color(hex: "#E91E8C")
        case .education: return Color(hex: "#8B5CF6")
        case .entertainment: return Color(hex: "#EAB308")
        case .clothing: return Color(hex: "#06B6D4")
        case .subscriptions: return Color(hex: "#64748B")
        case .other: return Color(hex: "#9CA3AF")
        }
    }
}

struct Expense: Identifiable, Codable {
    var id = UUID()
    var name: String
    var amount: Double
    var category: ExpenseCategory
    var type: ExpenseType
    var dueDay: Int?
    var isActive: Bool = true
    var createdAt: Date = Date()
}
