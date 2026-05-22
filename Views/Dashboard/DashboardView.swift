//
//  DashboardView.swift
//  DreamVault
//
//  Created by Byan Hasyif on 22/05/26.
//

import SwiftUI

struct DashboardView: View {

    @StateObject private var viewModel = DashboardViewModel()
    @State private var showAddGoal = false
    @State private var selectedCategory: SavingsCategory?

    private var filteredGoals: [DreamGoal] {
        guard let selectedCategory else { return viewModel.goals }
        return viewModel.goals.filter { $0.category == selectedCategory }
    }

    private var filteredTotalSavings: Double {
        filteredGoals.reduce(0) { $0 + $1.currentAmount }
    }

    private var filteredTotalTarget: Double {
        filteredGoals.reduce(0) { $0 + $1.targetAmount }
    }

    private var filteredProgress: Double {
        guard filteredTotalTarget > 0 else { return 0 }
        return min(filteredTotalSavings / filteredTotalTarget, 1)
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                GlassBackgroundView()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        TotalSavingHeaderView(
                            total: filteredTotalSavings,
                            target: filteredTotalTarget,
                            progress: filteredProgress,
                            goalCount: filteredGoals.count,
                            filterTitle: selectedCategory?.rawValue ?? "All Categories"
                        )

                        categoryFilter

                        if viewModel.goals.isEmpty {
                            emptyState
                        } else if filteredGoals.isEmpty {
                            emptyFilterState
                        } else {
                            goalList
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                    .padding(.bottom, 110)
                }

                addButton
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showAddGoal) {
            AddGoalView { goal in
                viewModel.addGoal(goal)
                selectedCategory = goal.category
                HapticService.notifySuccess()
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
    }

    private var categoryFilter: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Filter")
                    .font(.caption.weight(.bold))
                    .textCase(.uppercase)
                    .foregroundStyle(.white.opacity(0.68))

                Spacer()

                Text("\(filteredGoals.count) shown")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.62))
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    filterChip(title: "All", icon: "square.grid.2x2.fill", isSelected: selectedCategory == nil) {
                        selectedCategory = nil
                    }

                    ForEach(SavingsCategory.allCases) { category in
                        filterChip(title: category.rawValue, icon: category.icon, isSelected: selectedCategory == category) {
                            selectedCategory = category
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private var goalList: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(selectedCategory == nil ? "Active Dreams" : "\(selectedCategory?.rawValue ?? "") Dreams")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)

                Spacer()

                Text("\(filteredGoals.count)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Color.white.opacity(0.16))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            LazyVStack(spacing: 12) {
                ForEach(filteredGoals) { goal in
                    NavigationLink {
                        GoalDetailView(goal: binding(for: goal)) { type, amount in
                            switch type {
                            case .saving:
                                viewModel.addSavings(goal: goal, amount: amount)
                            case .expense:
                                viewModel.recordExpense(goal: goal, amount: amount)
                            }
                        } onDelete: {
                            viewModel.deleteGoal(goal)
                        }
                    } label: {
                        GoalCardView(goal: goal)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            viewModel.deleteGoal(goal)
                        } label: {
                            Label("Delete Dream", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Image(systemName: "moon.stars.fill")
                .font(.system(size: 48, weight: .semibold))
                .foregroundStyle(Color(hex: "4ECDC4"))
                .frame(width: 88, height: 88)
                .background(Color.white.opacity(0.14))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            VStack(spacing: 8) {
                Text("No Dreams Yet")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)

                Text("Create your first goal and start seeing every rupiah move you closer.")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.72))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button {
                showAddGoal = true
            } label: {
                Label("Create First Dream", systemImage: "plus")
                    .primaryActionStyle()
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .glassCard()
    }

    private var emptyFilterState: some View {
        VStack(spacing: 14) {
            Image(systemName: selectedCategory?.icon ?? "line.3.horizontal.decrease.circle.fill")
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(Color(hex: "FFD166"))
                .frame(width: 66, height: 66)
                .background(Color.white.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            Text("No goals in this category")
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)

            Text("Switch the filter or create a new dream in \(selectedCategory?.rawValue ?? "this category").")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.70))
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .glassCard()
    }

    private var addButton: some View {
        Button {
            showAddGoal = true
        } label: {
            Image(systemName: "plus")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 62, height: 62)
                .background(
                    LinearGradient(
                        colors: [Color.teal, Color(hex: "FF6B6B")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: .black.opacity(0.30), radius: 18, x: 0, y: 10)
        }
        .accessibilityLabel("Add new dream")
        .padding(.trailing, 20)
        .padding(.bottom, 24)
    }

    private func filterChip(title: String, icon: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(isSelected ? .black : .white)
                .padding(.horizontal, 12)
                .frame(height: 38)
                .background(isSelected ? Color(hex: "4ECDC4") : Color.white.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Color.white.opacity(isSelected ? 0.45 : 0.14), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private func binding(for goal: DreamGoal) -> Binding<DreamGoal> {
        Binding {
            viewModel.goals.first { $0.id == goal.id } ?? goal
        } set: { updatedGoal in
            guard let index = viewModel.goals.firstIndex(where: { $0.id == updatedGoal.id }) else { return }
            viewModel.goals[index] = updatedGoal
        }
    }
}

