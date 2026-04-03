//
//  HomeView.swift
//  FinanceAssignment
//
//  Created by Jaydip Gadhiya on 03/04/26.
//


import SwiftUI

struct HomeView: View {
    @EnvironmentObject var dataService: DataService
    @State private var showAddTransaction = false

    var body: some View {
        NavigationView {
            Group {
                if dataService.isLoading {
                    ProgressView("Loading...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            BalanceCardView()
                            SummaryRowView()

                            if dataService.transactions.isEmpty {
                                emptyState
                            } else {
                                SavingsProgressView()
                                if !dataService.spendingByCategory.isEmpty {
                                    SpendingChartView(data: dataService.spendingByCategory)
                                }
                                RecentTransactionsView()
                            }

                            Spacer(minLength: 80)
                        }
                        .padding(.top, 8)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("My Finance")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddTransaction = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.accentColor)
                    }
                }
            }
            .sheet(isPresented: $showAddTransaction) {
                AddTransactionView()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            Text("No Transactions Available")
                .font(.headline)
                .foregroundColor(.primary)
            Text("Tap + to add your first transaction\nand start tracking your finances.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button(action: { showAddTransaction = true }) {
                Label("Add Transaction", systemImage: "plus")
            }
            .primaryButton()
            .padding(.horizontal, 40)
        }
        .padding(.top, 40)
        .padding(.horizontal)
    }
}

// MARK: - Balance Card
struct BalanceCardView: View {
    @EnvironmentObject var dataService: DataService

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.accentColor, Color.accentColor.opacity(0.7)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .cornerRadius(24)

            VStack(spacing: 8) {
                Text("Current Balance")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.85))
                Text(AppFormatters.formatCurrency(dataService.totalBalance))
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("Updated just now")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            .padding(.vertical, 24)
        }
        .padding(.horizontal)
        .shadow(color: Color.accentColor.opacity(0.3), radius: 12, x: 0, y: 6)
    }
}

// MARK: - Summary Row
struct SummaryRowView: View {
    @EnvironmentObject var dataService: DataService

    var body: some View {
        HStack(spacing: 12) {
            SummaryCardView(title: "Income", amount: dataService.totalIncome,
                            icon: "arrow.down.circle.fill", color: .green)
            SummaryCardView(title: "Expenses", amount: dataService.totalExpenses,
                            icon: "arrow.up.circle.fill", color: .red)
        }
        .padding(.horizontal)
    }
}

struct SummaryCardView: View {
    let title: String
    let amount: Double
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon).foregroundColor(color).font(.title3)
                Spacer()
            }
            Text(title).font(.caption).foregroundColor(.secondary)
            Text(AppFormatters.formatCurrency(amount))
                .font(.headline).foregroundColor(.primary)
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .cardStyle()
    }
}

// MARK: - Savings Progress
struct SavingsProgressView: View {
    @EnvironmentObject var dataService: DataService

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Monthly Savings Rate").font(.headline)
                Spacer()
                Text("\(Int(dataService.savingsRate * 100))%")
                    .font(.headline)
                    .foregroundColor(dataService.savingsRate >= 0.2 ? .green : .orange)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6).fill(Color(.systemGray5)).frame(height: 10)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(LinearGradient(colors: [.green, .mint], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * CGFloat(dataService.savingsRate), height: 10)
                        .animation(.easeOut(duration: 0.8), value: dataService.savingsRate)
                }
            }
            .frame(height: 10)
            HStack {
                Text("Income: \(AppFormatters.formatCurrency(dataService.currentMonthIncome))")
                    .font(.caption).foregroundColor(.secondary)
                Spacer()
                Text("Spent: \(AppFormatters.formatCurrency(dataService.currentMonthExpenses))")
                    .font(.caption).foregroundColor(.secondary)
            }
        }
        .padding()
        .cardStyle()
        .padding(.horizontal)
    }
}

// MARK: - Recent Transactions
struct RecentTransactionsView: View {
    @EnvironmentObject var dataService: DataService

    var recentTransactions: [Transaction] { Array(dataService.transactions.prefix(5)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Transactions").font(.headline)
                Spacer()
                NavigationLink("See All") { TransactionsView() }
                    .font(.subheadline).foregroundColor(.accentColor)
            }
            ForEach(recentTransactions) { transaction in
                TransactionRowView(transaction: transaction)
                if transaction.id != recentTransactions.last?.id {
                    Divider().padding(.leading, 52)
                }
            }
        }
        .padding()
        .cardStyle()
        .padding(.horizontal)
    }
}
