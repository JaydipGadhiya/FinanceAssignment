//
//  TransactionType.swift
//  FinanceAssignment
//
//  Created by Jaydip Gadhiya on 03/04/26.
//


import Foundation

enum TransactionType: String, CaseIterable {
    case income = "Income"
    case expense = "Expense"
}

enum TransactionCategory: String, CaseIterable {
    case food = "Food"
    case transport = "Transport"
    case shopping = "Shopping"
    case entertainment = "Entertainment"
    case health = "Health"
    case utilities = "Utilities"
    case education = "Education"
    case salary = "Salary"
    case freelance = "Freelance"
    case investment = "Investment"
    case other = "Other"

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .shopping: return "bag.fill"
        case .entertainment: return "tv.fill"
        case .health: return "cross.fill"
        case .utilities: return "bolt.fill"
        case .education: return "book.fill"
        case .salary: return "briefcase.fill"
        case .freelance: return "laptopcomputer"
        case .investment: return "chart.line.uptrend.xyaxis"
        case .other: return "circle.grid.3x3.fill"
        }
    }

    var isIncomeCategory: Bool {
        switch self {
        case .salary, .freelance, .investment, .other: return true
        default: return false
        }
    }
}

struct Transaction: Identifiable {
    var id: UUID
    var amount: Double
    var type: TransactionType
    var category: TransactionCategory
    var date: Date
    var note: String
    var title: String

    init(id: UUID = UUID(), amount: Double, type: TransactionType,
         category: TransactionCategory, date: Date = Date(),
         note: String = "", title: String) {
        self.id = id
        self.amount = amount
        self.type = type
        self.category = category
        self.date = date
        self.note = note
        self.title = title
    }
}

extension Transaction {
    init(from entity: TransactionEntity) {
        self.id = entity.id ?? UUID()
        self.amount = entity.amount
        self.type = TransactionType(rawValue: entity.type ?? "expense") ?? .expense
        self.category = TransactionCategory(rawValue: entity.category ?? "other") ?? .other
        self.date = entity.date ?? Date()
        self.note = entity.note ?? ""
        self.title = entity.title ?? ""
    }
}
