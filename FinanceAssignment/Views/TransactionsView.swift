//
//  TransactionsView.swift
//  FinanceAssignment
//
//  Created by Jaydip Gadhiya on 03/04/26.
//


import SwiftUI

struct TransactionsView: View {
    @EnvironmentObject var dataService: DataService
    @State private var searchText = ""
    @State private var selectedFilter: FilterOption = .all
    @State private var showAddTransaction = false
    @State private var transactionToEdit: Transaction? = nil

    enum FilterOption: String, CaseIterable {
        case all = "All"
        case income = "Income"
        case expense = "Expense"
    }

    var filteredTransactions: [Transaction] {
        dataService.transactions
            .filter { tx in
                switch selectedFilter {
                case .all: return true
                case .income: return tx.type == .income
                case .expense: return tx.type == .expense
                }
            }
            .filter { tx in
                guard !searchText.isEmpty else { return true }
                return tx.title.localizedCaseInsensitiveContains(searchText)
                    || tx.category.rawValue.localizedCaseInsensitiveContains(searchText)
                    || tx.note.localizedCaseInsensitiveContains(searchText)
            }
    }

    var groupedTransactions: [(key: String, transactions: [Transaction])] {
        let grouped = Dictionary(grouping: filteredTransactions) { tx in
            AppFormatters.relativeDate(tx.date)
        }
        return grouped
            .sorted { a, b in
                let dateA = filteredTransactions.first(where: { AppFormatters.relativeDate($0.date) == a.key })?.date ?? Date()
                let dateB = filteredTransactions.first(where: { AppFormatters.relativeDate($0.date) == b.key })?.date ?? Date()
                return dateA > dateB
            }
            .map { (key: $0.key, transactions: $0.value) }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(FilterOption.allCases, id: \.self) { option in
                            FilterChip(title: option.rawValue, isSelected: selectedFilter == option) {
                                withAnimation { selectedFilter = option }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }

                if dataService.transactions.isEmpty && searchText.isEmpty {
                    noTransactionsView
                } else if filteredTransactions.isEmpty {
                    EmptyStateView(
                        icon: selectedFilter == .income ? "arrow.down.circle" : "arrow.up.circle",
                        message: searchText.isEmpty
                            ? "No \(selectedFilter.rawValue.lowercased()) transactions yet."
                            : "No results for \"\(searchText)\""
                    )
                    .frame(maxHeight: .infinity)
                } else {
                    List {
                        ForEach(groupedTransactions, id: \.key) { group in
                            Section(header: Text(group.key).font(.subheadline).textCase(nil)) {
                                ForEach(group.transactions) { transaction in
                                    TransactionRowView(transaction: transaction)
                                        .contentShape(Rectangle())
                                        .onTapGesture { transactionToEdit = transaction }
                                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                            Button(role: .destructive) {
                                                dataService.deleteTransaction(transaction)
                                            } label: {
                                                Image(systemName: "trash")
                                            }
                                            
                                            Button { transactionToEdit = transaction } label: {
                                                Image(systemName: "pencil")
                                            }
                                            .tint(.orange)
                                        }
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Transactions")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search transactions")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddTransaction = true }) {
                        Image(systemName: "plus.circle.fill").font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showAddTransaction) { AddTransactionView() }
            .sheet(item: $transactionToEdit) { tx in AddTransactionView(editingTransaction: tx) }
        }
    }

    private var noTransactionsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "list.bullet.rectangle")
                .font(.system(size: 52))
                .foregroundColor(.secondary)
            Text("No Transactions Available")
                .font(.headline)
            Text("Start recording your income and\nexpenses to track your finances.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button(action: { showAddTransaction = true }) {
                Label("Add Transaction", systemImage: "plus")
            }
            .primaryButton()
            .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}
