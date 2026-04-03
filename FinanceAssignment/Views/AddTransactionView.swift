//
//  AddTransactionView.swift
//  FinanceAssignment
//
//  Created by Jaydip Gadhiya on 03/04/26.
//


import SwiftUI

struct AddTransactionView: View {
    @EnvironmentObject var dataService: DataService
    @Environment(\.dismiss) var dismiss

    var editingTransaction: Transaction?

    @State private var title = ""
    @State private var amountText = ""
    @State private var selectedType: TransactionType = .expense
    @State private var selectedCategory: TransactionCategory = .food
    @State private var date = Date()
    @State private var note = ""
    @State private var showError = false
    @State private var errorMessage = ""

    var isEditing: Bool { editingTransaction != nil }

    var availableCategories: [TransactionCategory] {
        TransactionCategory.allCases.filter { category in
            if selectedType == .income {
                return category.isIncomeCategory
            } else {
                return !category.isIncomeCategory
            }
        }
    }

    var body: some View {
        NavigationView {
            Form {
                // Type Picker
                Section {
                    Picker("Type", selection: $selectedType) {
                        ForEach(TransactionType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: selectedType) { _, _ in
                        selectedCategory = availableCategories.first ?? .food
                    }
                }

                // Details
                Section("Details") {
                    HStack {
                        Text("Title")
                            .foregroundColor(.secondary)
                        Spacer()
                        TextField("e.g. Grocery", text: $title)
                            .multilineTextAlignment(.trailing)
                    }

                    HStack {
                        Text("Amount (₹)")
                            .foregroundColor(.secondary)
                        Spacer()
                        TextField("0.00", text: $amountText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }

                    Picker("Category", selection: $selectedCategory) {
                        ForEach(availableCategories, id: \.self) { cat in
                            HStack {
                                Image(systemName: cat.icon)
                                Text(cat.rawValue)
                            }
                            .tag(cat)
                        }
                    }

                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }

                // Note
                Section("Note (Optional)") {
                    TextField("Add a note...", text: $note, axis: .vertical)
                        .lineLimit(3)
                }
            }
            .navigationTitle(isEditing ? "Edit Transaction" : "Add Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isEditing ? "Update" : "Save") {
                        save()
                    }
                    .fontWeight(.semibold)
                }
            }
            .alert("Invalid Input", isPresented: $showError) {
                Button("OK") {}
            } message: {
                Text(errorMessage)
            }
        }
        .onAppear { populateIfEditing() }
    }

    private func populateIfEditing() {
        guard let tx = editingTransaction else { return }
        title = tx.title
        amountText = String(format: "%.2f", tx.amount)
        selectedType = tx.type
        selectedCategory = tx.category
        date = tx.date
        note = tx.note
    }

    private func save() {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter a title."
            showError = true
            return
        }
        guard let amount = Double(amountText), amount > 0 else {
            errorMessage = "Please enter a valid amount greater than 0."
            showError = true
            return
        }

        let tx = Transaction(
            id: editingTransaction?.id ?? UUID(),
            amount: amount,
            type: selectedType,
            category: selectedCategory,
            date: date,
            note: note,
            title: title.trimmingCharacters(in: .whitespaces)
        )

        if isEditing {
            dataService.updateTransaction(tx)
        } else {
            dataService.addTransaction(tx)
        }

        dismiss()
    }
}
