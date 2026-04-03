//
//  InsightsView.swift
//  FinanceAssignment
//
//  Created by Jaydip Gadhiya on 03/04/26.
//


import SwiftUI

struct InsightsView: View {
    @EnvironmentObject var dataService: DataService

    var body: some View {
        NavigationView {
            Group {
                if dataService.transactions.isEmpty {
                    noDataView
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            WeeklyComparisonView()
                            CategoryBreakdownView()
                            MonthlyTrendView()
                            TransactionPatternsView()
                            Spacer(minLength: 80)
                        }
                        .padding(.top, 12)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Insights")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var noDataView: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 52))
                .foregroundColor(.secondary)
            Text("No Insights Yet")
                .font(.headline)
            Text("Add transactions to see spending\npatterns and financial insights.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

// MARK: - Weekly Comparison
struct WeeklyComparisonView: View {
    @EnvironmentObject var dataService: DataService

    var percentageChange: Double {
        guard dataService.lastWeekExpenses > 0 else { return 0 }
        return (dataService.thisWeekExpenses - dataService.lastWeekExpenses) / dataService.lastWeekExpenses * 100
    }

    var isImproving: Bool { dataService.thisWeekExpenses <= dataService.lastWeekExpenses }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Week vs Last Week").font(.headline)
            HStack(spacing: 0) {
                weekColumn(label: "This Week", amount: dataService.thisWeekExpenses, color: .accentColor)
                Divider()
                weekColumn(label: "Last Week", amount: dataService.lastWeekExpenses, color: .secondary)
            }
            HStack {
                Image(systemName: isImproving ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                    .foregroundColor(isImproving ? .green : .red)
                Text(isImproving
                     ? "Great! You spent \(String(format: "%.1f", abs(percentageChange)))% less this week."
                     : "You spent \(String(format: "%.1f", abs(percentageChange)))% more this week.")
                    .font(.caption).foregroundColor(.secondary)
            }
            WeeklyBarChart(data: dataService.weeklySpending)
        }
        .padding()
        .cardStyle()
        .padding(.horizontal)
    }

    private func weekColumn(label: String, amount: Double, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(label).font(.caption).foregroundColor(.secondary)
            Text(AppFormatters.formatCurrency(amount))
                .font(.title3).fontWeight(.bold).foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
    }
}

struct WeeklyBarChart: View {
    let data: [(day: String, amount: Double)]
    private var maxAmount: Double { data.map { $0.amount }.max() ?? 1 }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(data, id: \.day) { item in
                VStack(spacing: 4) {
                    GeometryReader { geo in
                        VStack {
                            Spacer()
                            RoundedRectangle(cornerRadius: 6)
                                .fill(item.amount > 0
                                    ? LinearGradient(colors: [.accentColor, .accentColor.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                                    : LinearGradient(colors: [Color(.systemGray5), Color(.systemGray5)], startPoint: .top, endPoint: .bottom))
                                .frame(height: max(CGFloat(item.amount / maxAmount) * geo.size.height, 4))
                        }
                    }
                    Text(item.day).font(.caption2).foregroundColor(.secondary)
                }
            }
        }
        .frame(height: 80)
    }
}

// MARK: - Category Breakdown
struct CategoryBreakdownView: View {
    @EnvironmentObject var dataService: DataService

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Spending by Category").font(.headline)
            if dataService.spendingByCategory.isEmpty {
                Text("No expense data yet.").font(.subheadline).foregroundColor(.secondary)
            } else {
                let total = dataService.spendingByCategory.reduce(0) { $0 + $1.amount }
                ForEach(dataService.spendingByCategory.prefix(6), id: \.category) { item in
                    VStack(spacing: 6) {
                        HStack {
                            Image(systemName: item.category.icon)
                                .foregroundColor(AppColors.categoryColor(item.category)).frame(width: 20)
                            Text(item.category.rawValue).font(.subheadline)
                            Spacer()
                            Text(AppFormatters.formatCurrency(item.amount))
                                .font(.subheadline).fontWeight(.medium)
                            Text("\(Int(item.amount / total * 100))%")
                                .font(.caption).foregroundColor(.secondary).frame(width: 32, alignment: .trailing)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4).fill(Color(.systemGray5)).frame(height: 6)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(AppColors.categoryColor(item.category))
                                    .frame(width: geo.size.width * CGFloat(item.amount / total), height: 6)
                            }
                        }
                        .frame(height: 6)
                    }
                }
            }
        }
        .padding()
        .cardStyle()
        .padding(.horizontal)
    }
}

// MARK: - Monthly Trend
struct MonthlyTrendView: View {
    @EnvironmentObject var dataService: DataService

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This Month").font(.headline)
            HStack(spacing: 16) {
                InsightStatView(title: "Income", value: AppFormatters.formatCurrency(dataService.currentMonthIncome), icon: "arrow.down.circle.fill", color: .green)
                InsightStatView(title: "Expenses", value: AppFormatters.formatCurrency(dataService.currentMonthExpenses), icon: "arrow.up.circle.fill", color: .red)
                InsightStatView(title: "Saved", value: AppFormatters.formatCurrency(max(dataService.currentMonthIncome - dataService.currentMonthExpenses, 0)), icon: "banknote.fill", color: .blue)
            }
        }
        .padding()
        .cardStyle()
        .padding(.horizontal)
    }
}

struct InsightStatView: View {
    let title: String; let value: String; let icon: String; let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon).foregroundColor(color).font(.title3)
            Text(value).font(.caption).fontWeight(.bold).foregroundColor(.primary).minimumScaleFactor(0.6).lineLimit(1)
            Text(title).font(.caption2).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 8)
        .background(color.opacity(0.08)).cornerRadius(12)
    }
}

// MARK: - Patterns
struct TransactionPatternsView: View {
    @EnvironmentObject var dataService: DataService

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Patterns").font(.headline)
            if let highest = dataService.highestSpendingCategory {
                PatternRow(icon: highest.icon, color: AppColors.categoryColor(highest), title: "Highest Spending", value: highest.rawValue)
            }
            if let frequent = dataService.mostFrequentCategory {
                PatternRow(icon: frequent.icon, color: AppColors.categoryColor(frequent), title: "Most Frequent", value: frequent.rawValue)
            }
            PatternRow(icon: "chart.line.uptrend.xyaxis", color: .blue, title: "Total Transactions", value: "\(dataService.transactions.count)")
            PatternRow(icon: "percent", color: .green, title: "Savings Rate", value: "\(Int(dataService.savingsRate * 100))%")
        }
        .padding()
        .cardStyle()
        .padding(.horizontal)
    }
}

struct PatternRow: View {
    let icon: String; let color: Color; let title: String; let value: String

    var body: some View {
        HStack {
            Image(systemName: icon).foregroundColor(color).frame(width: 24)
            Text(title).font(.subheadline).foregroundColor(.secondary)
            Spacer()
            Text(value).font(.subheadline).fontWeight(.semibold).foregroundColor(.primary)
        }
    }
}
