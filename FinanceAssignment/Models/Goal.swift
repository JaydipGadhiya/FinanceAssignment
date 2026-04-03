//
//  GoalType.swift
//  FinanceAssignment
//
//  Created by Jaydip Gadhiya on 03/04/26.
//


import Foundation

enum GoalType: String, CaseIterable {
    case monthlySavings = "Monthly Savings"
    case noSpendChallenge = "No-Spend Challenge"
    case budgetLimit = "Budget Limit"
    case streakSaving = "Saving Streak"
    case spendingAlert = "Spending Alert"

    var icon: String {
        switch self {
        case .monthlySavings: return "banknote.fill"
        case .noSpendChallenge: return "xmark.circle.fill"
        case .budgetLimit: return "gauge.medium"
        case .streakSaving: return "flame.fill"
        case .spendingAlert: return "bell.fill"
        }
    }

    var description: String {
        switch self {
        case .monthlySavings: return "Set a monthly savings target"
        case .noSpendChallenge: return "Go a number of days without spending"
        case .budgetLimit: return "Set a spending limit for a category"
        case .streakSaving: return "Save every day to build a streak"
        case .spendingAlert: return "Get alerted when spending exceeds limit"
        }
    }
}

struct Goal: Identifiable {
    var id: UUID
    var title: String
    var type: GoalType
    var targetAmount: Double
    var currentAmount: Double
    var targetDate: Date?
    var category: TransactionCategory?
    var isCompleted: Bool
    var streakDays: Int
    var createdAt: Date

    init(id: UUID = UUID(), title: String, type: GoalType,
         targetAmount: Double, currentAmount: Double = 0,
         targetDate: Date? = nil, category: TransactionCategory? = nil,
         isCompleted: Bool = false, streakDays: Int = 0,
         createdAt: Date = Date()) {
        self.id = id
        self.title = title
        self.type = type
        self.targetAmount = targetAmount
        self.currentAmount = currentAmount
        self.targetDate = targetDate
        self.category = category
        self.isCompleted = isCompleted
        self.streakDays = streakDays
        self.createdAt = createdAt
    }

    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(currentAmount / targetAmount, 1.0)
    }

    var progressPercentage: Int { Int(progress * 100) }

    var remainingAmount: Double { max(targetAmount - currentAmount, 0) }
}

extension Goal {
    init(from entity: GoalEntity) {
        self.id = entity.id ?? UUID()
        self.title = entity.title ?? ""
        self.type = GoalType(rawValue: entity.type ?? "monthlySavings") ?? .monthlySavings
        self.targetAmount = entity.targetAmount
        self.currentAmount = entity.currentAmount
        self.targetDate = entity.targetDate
        self.category = entity.category.flatMap { TransactionCategory(rawValue: $0) }
        self.isCompleted = entity.isCompleted
        self.streakDays = Int(entity.streakDays)
        self.createdAt = entity.createdAt ?? Date()
    }
}
