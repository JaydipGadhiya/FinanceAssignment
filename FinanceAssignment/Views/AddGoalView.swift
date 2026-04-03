//
//  AddGoalView.swift
//  FinanceAssignment
//
//  Created by Jaydip Gadhiya on 03/04/26.
//


import SwiftUI

struct AddGoalView: View {
    @EnvironmentObject var dataService: DataService
    @Environment(\.dismiss) var dismiss

    var editingGoal: Goal?

    @State private var title = ""
    @State private var targetAmountText = ""
    @State private var currentAmountText = ""
    @State private var selectedType: GoalType = .monthlySavings
    @State private var selectedCategory: TransactionCategory = .food
    @State private var targetDate = Date()
    @State private var hasTargetDate = false
    @State private var showError = false
    @State private var errorMessage = ""

    var isEditing: Bool { editingGoal != nil }

    var body: some View {
        NavigationView {
            Form {
                Section("Goal Type") {
                    Picker("Type", selection: $selectedType) {
                        ForEach(GoalType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.rawValue)
                            }.tag(type)
                        }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("About this goal")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(selectedType.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Section("Details") {
                    HStack {
                        Text("Title")
                            .foregroundColor(.secondary)
                        Spacer()
                        TextField("Goal name", text: $title)
                            .multilineTextAlignment(.trailing)
                    }

                    HStack {
                        Text(selectedType == .noSpendChallenge ? "Target Days" : "Target Amount (₹)")
                            .foregroundColor(.secondary)
                        Spacer()
                        TextField("0", text: $targetAmountText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }

                    HStack {
                        Text("Current Progress")
                            .foregroundColor(.secondary)
                        Spacer()
                        TextField("0", text: $currentAmountText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }

                    if selectedType == .budgetLimit || selectedType == .spendingAlert {
                        Picker("Category", selection: $selectedCategory) {
                            ForEach(TransactionCategory.allCases, id: \.self) { cat in
                                HStack {
                                    Image(systemName: cat.icon)
                                    Text(cat.rawValue)
                                }.tag(cat)
                            }
                        }
                    }

                    Toggle("Set Target Date", isOn: $hasTargetDate)
                    if hasTargetDate {
                        DatePicker("Target Date", selection: $targetDate, in: Date()..., displayedComponents: .date)
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Goal" : "New Goal")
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
        guard let g = editingGoal else { return }
        title = g.title
        targetAmountText = String(format: "%.0f", g.targetAmount)
        currentAmountText = String(format: "%.0f", g.currentAmount)
        selectedType = g.type
        selectedCategory = g.category ?? .food
        if let d = g.targetDate { targetDate = d; hasTargetDate = true }
    }

    private func save() {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter a goal title."
            showError = true
            return
        }
        guard let target = Double(targetAmountText), target > 0 else {
            errorMessage = "Please enter a valid target."
            showError = true
            return
        }
        let current = Double(currentAmountText) ?? 0

        let goal = Goal(
            id: editingGoal?.id ?? UUID(),
            title: title.trimmingCharacters(in: .whitespaces),
            type: selectedType,
            targetAmount: target,
            currentAmount: current,
            targetDate: hasTargetDate ? targetDate : nil,
            category: (selectedType == .budgetLimit || selectedType == .spendingAlert) ? selectedCategory : nil,
            isCompleted: current >= target,
            streakDays: selectedType == .streakSaving ? Int(current) : (editingGoal?.streakDays ?? 0)
        )

        if isEditing {
            dataService.updateGoal(goal)
        } else {
            dataService.addGoal(goal)
        }
        dismiss()
    }
}
