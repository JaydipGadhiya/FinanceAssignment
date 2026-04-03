//
//  GoalsView.swift
//  FinanceAssignment
//
//  Created by Jaydip Gadhiya on 03/04/26.
//


import SwiftUI

struct GoalsView: View {
    @EnvironmentObject var dataService: DataService
    @State private var showAddGoal = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    if dataService.goals.isEmpty {
                        noGoalsView
                    } else {
                        ForEach(dataService.goals) { goal in
                            GoalCardView(goal: goal).padding(.horizontal)
                        }
                    }
                    GoalIdeasView()
                    Spacer(minLength: 80)
                }
                .padding(.top, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Goals & Challenges")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddGoal = true }) {
                        Image(systemName: "plus.circle.fill").font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showAddGoal) { AddGoalView() }
        }
    }

    private var noGoalsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "target")
                .font(.system(size: 52))
                .foregroundColor(.secondary)
            Text("No Goals Set")
                .font(.headline)
            Text("Set a financial goal to stay\nmotivated and build better habits.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button(action: { showAddGoal = true }) {
                Label("Create a Goal", systemImage: "plus")
            }
            .primaryButton()
            .padding(.horizontal, 40)
        }
        .padding(.vertical, 40)
        .padding(.horizontal)
    }
}

struct GoalCardView: View {
    @EnvironmentObject var dataService: DataService
    let goal: Goal
    @State private var showEdit = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                ZStack {
                    Circle().fill(Color.accentColor.opacity(0.15)).frame(width: 44, height: 44)
                    Image(systemName: goal.type.icon).foregroundColor(.accentColor).font(.system(size: 18))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(goal.title).font(.headline)
                    Text(goal.type.rawValue).font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                if goal.type == .streakSaving && goal.streakDays > 0 {
                    HStack(spacing: 2) {
                        Image(systemName: "flame.fill").foregroundColor(.orange).font(.caption)
                        Text("\(goal.streakDays)d").font(.caption).fontWeight(.bold).foregroundColor(.orange)
                    }
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Color.orange.opacity(0.1)).cornerRadius(8)
                }
                Menu {
                    Button("Edit") { showEdit = true }
                    Button(role: .destructive) { dataService.deleteGoal(goal) } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle").foregroundColor(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(AppFormatters.formatCurrency(goal.currentAmount)).font(.subheadline).fontWeight(.semibold)
                    Text("of").font(.caption).foregroundColor(.secondary)
                    Text(AppFormatters.formatCurrency(goal.targetAmount)).font(.subheadline).foregroundColor(.secondary)
                    Spacer()
                    Text("\(goal.progressPercentage)%")
                        .font(.subheadline).fontWeight(.bold)
                        .foregroundColor(goal.progress >= 1.0 ? .green : .accentColor)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6).fill(Color(.systemGray5)).frame(height: 10)
                        RoundedRectangle(cornerRadius: 6)
                            .fill(goal.progress >= 1.0
                                ? LinearGradient(colors: [.green, .mint], startPoint: .leading, endPoint: .trailing)
                                : LinearGradient(colors: [.accentColor, .accentColor.opacity(0.7)], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * CGFloat(min(goal.progress, 1.0)), height: 10)
                    }
                }
                .frame(height: 10)
            }

            if goal.progress < 1.0 {
                Text("\(AppFormatters.formatCurrency(goal.remainingAmount)) remaining")
                    .font(.caption).foregroundColor(.secondary)
            } else {
                Label("Goal Achieved! 🎉", systemImage: "checkmark.circle.fill")
                    .font(.caption).fontWeight(.medium).foregroundColor(.green)
            }
        }
        .padding()
        .cardStyle()
        .sheet(isPresented: $showEdit) { AddGoalView(editingGoal: goal) }
    }
}

struct GoalIdeasView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Goal Types").font(.headline).padding(.horizontal)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(GoalType.allCases, id: \.self) { type in
                        VStack(spacing: 8) {
                            Image(systemName: type.icon)
                                .font(.title2).foregroundColor(.accentColor)
                                .frame(width: 44, height: 44)
                                .background(Color.accentColor.opacity(0.1)).cornerRadius(12)
                            Text(type.rawValue)
                                .font(.caption).fontWeight(.medium)
                                .multilineTextAlignment(.center).frame(width: 70)
                        }
                        .padding(.vertical, 12).padding(.horizontal, 8)
                        .background(Color(.secondarySystemBackground)).cornerRadius(14)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}
