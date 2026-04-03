//
//  DataService.swift
//  FinanceAssignment
//
//  Created by Jaydip Gadhiya on 03/04/26.
//


import Foundation
import CoreData
import Combine

class DataService: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var goals: [Goal] = []
    @Published var isLoading: Bool = false

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = PersistenceController.shared.context) {
        self.context = context
        fetchAll()
    }

    // MARK: - Fetch
    func fetchAll() {
        isLoading = true
        fetchTransactions()
        fetchGoals()
        isLoading = false
    }

    private func fetchTransactions() {
        let request: NSFetchRequest<TransactionEntity> = TransactionEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        do {
            let entities = try context.fetch(request)
            transactions = entities.map { Transaction(from: $0) }
        } catch {
            print("Fetch transactions error: \(error)")
            transactions = []
        }
    }

    private func fetchGoals() {
        let request: NSFetchRequest<GoalEntity> = GoalEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        do {
            let entities = try context.fetch(request)
            goals = entities.map { Goal(from: $0) }
        } catch {
            print("Fetch goals error: \(error)")
            goals = []
        }
    }

    private func save() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("Save error: \(error)")
        }
    }

    // MARK: - Transactions CRUD
    func addTransaction(_ tx: Transaction) {
        let entity = TransactionEntity(context: context)
        entity.id = tx.id
        entity.title = tx.title
        entity.amount = tx.amount
        entity.type = tx.type.rawValue
        entity.category = tx.category.rawValue
        entity.date = tx.date
        entity.note = tx.note
        save()
        fetchTransactions()
    }

    func updateTransaction(_ tx: Transaction) {
        let request: NSFetchRequest<TransactionEntity> = TransactionEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", tx.id as CVarArg)
        guard let entity = (try? context.fetch(request))?.first else { return }
        entity.title = tx.title
        entity.amount = tx.amount
        entity.type = tx.type.rawValue
        entity.category = tx.category.rawValue
        entity.date = tx.date
        entity.note = tx.note
        save()
        fetchTransactions()
    }

    func deleteTransaction(_ tx: Transaction) {
        let request: NSFetchRequest<TransactionEntity> = TransactionEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", tx.id as CVarArg)
        guard let entity = (try? context.fetch(request))?.first else { return }
        context.delete(entity)
        save()
        fetchTransactions()
    }

    // MARK: - Goals CRUD
    func addGoal(_ goal: Goal) {
        let entity = GoalEntity(context: context)
        entity.id = goal.id
        entity.title = goal.title
        entity.type = goal.type.rawValue
        entity.targetAmount = goal.targetAmount
        entity.currentAmount = goal.currentAmount
        entity.targetDate = goal.targetDate
        entity.category = goal.category?.rawValue
        entity.isCompleted = goal.isCompleted
        entity.streakDays = Int32(goal.streakDays)
        entity.createdAt = goal.createdAt
        save()
        fetchGoals()
    }

    func updateGoal(_ goal: Goal) {
        let request: NSFetchRequest<GoalEntity> = GoalEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", goal.id as CVarArg)
        guard let entity = (try? context.fetch(request))?.first else { return }
        entity.title = goal.title
        entity.type = goal.type.rawValue
        entity.targetAmount = goal.targetAmount
        entity.currentAmount = goal.currentAmount
        entity.targetDate = goal.targetDate
        entity.category = goal.category?.rawValue
        entity.isCompleted = goal.isCompleted
        entity.streakDays = Int32(goal.streakDays)
        save()
        fetchGoals()
    }

    func deleteGoal(_ goal: Goal) {
        let request: NSFetchRequest<GoalEntity> = GoalEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", goal.id as CVarArg)
        guard let entity = (try? context.fetch(request))?.first else { return }
        context.delete(entity)
        save()
        fetchGoals()
    }

    // MARK: - Computed Analytics
    var totalBalance: Double {
        let income = transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
        let expense = transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
        return income - expense
    }

    var totalIncome: Double {
        transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
    }

    var totalExpenses: Double {
        transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }

    var currentMonthTransactions: [Transaction] {
        let cal = Calendar.current
        let now = Date()
        return transactions.filter { cal.isDate($0.date, equalTo: now, toGranularity: .month) }
    }

    var currentMonthExpenses: Double {
        currentMonthTransactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }

    var currentMonthIncome: Double {
        currentMonthTransactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
    }

    var spendingByCategory: [(category: TransactionCategory, amount: Double)] {
        var dict: [TransactionCategory: Double] = [:]
        for tx in transactions.filter({ $0.type == .expense }) {
            dict[tx.category, default: 0] += tx.amount
        }
        return dict.map { (category: $0.key, amount: $0.value) }.sorted { $0.amount > $1.amount }
    }

    var weeklySpending: [(day: String, amount: Double)] {
        let cal = Calendar.current
        let today = Date()
        let days = ["Sun","Mon","Tue","Wed","Thu","Fri","Sat"]
        return (0..<7).reversed().map { offset -> (day: String, amount: Double) in
            let date = cal.date(byAdding: .day, value: -offset, to: today) ?? today
            let dayIndex = cal.component(.weekday, from: date) - 1
            let amount = transactions
                .filter { $0.type == .expense && cal.isDate($0.date, inSameDayAs: date) }
                .reduce(0) { $0 + $1.amount }
            return (day: days[dayIndex], amount: amount)
        }
    }

    var thisWeekExpenses: Double {
        let cal = Calendar.current
        let today = Date()
        return (0..<7).compactMap { cal.date(byAdding: .day, value: -$0, to: today) }
            .flatMap { d in transactions.filter { $0.type == .expense && cal.isDate($0.date, inSameDayAs: d) } }
            .reduce(0) { $0 + $1.amount }
    }

    var lastWeekExpenses: Double {
        let cal = Calendar.current
        let today = Date()
        return (7..<14).compactMap { cal.date(byAdding: .day, value: -$0, to: today) }
            .flatMap { d in transactions.filter { $0.type == .expense && cal.isDate($0.date, inSameDayAs: d) } }
            .reduce(0) { $0 + $1.amount }
    }

    var highestSpendingCategory: TransactionCategory? { spendingByCategory.first?.category }

    var mostFrequentCategory: TransactionCategory? {
        var counts: [TransactionCategory: Int] = [:]
        transactions.filter { $0.type == .expense }.forEach { counts[$0.category, default: 0] += 1 }
        return counts.max(by: { $0.value < $1.value })?.key
    }

    var savingsRate: Double {
        guard currentMonthIncome > 0 else { return 0 }
        return max((currentMonthIncome - currentMonthExpenses) / currentMonthIncome, 0)
    }
}
