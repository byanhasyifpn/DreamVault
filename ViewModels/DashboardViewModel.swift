//
//  DashboardViewModel.swift
//  DreamVault
//
//  Created by Byan Hasyif on 22/05/26.
//

import Foundation
import SwiftUI
import Combine

final class DashboardViewModel: ObservableObject {

    @Published var goals: [DreamGoal] = []

    init() {
        loadGoals()
    }

    var totalSavings: Double {
        goals.reduce(0) { $0 + $1.currentAmount }
    }

    var totalTarget: Double {
        goals.reduce(0) { $0 + $1.targetAmount }
    }

    var overallProgress: Double {
        guard totalTarget > 0 else { return 0 }
        return min(totalSavings / totalTarget, 1)
    }

    func addGoal(_ goal: DreamGoal) {
        goals.append(goal)
        saveGoals()
    }

    func addSavings(goal: DreamGoal, amount: Double) {
        updateSavings(goal: goal, amount: amount)
    }

    func recordExpense(goal: DreamGoal, amount: Double) {
        updateSavings(goal: goal, amount: -amount)
    }

    func deleteGoal(at offsets: IndexSet) {
        goals.remove(atOffsets: offsets)
        saveGoals()
    }

    func deleteGoal(_ goal: DreamGoal) {
        goals.removeAll { $0.id == goal.id }
        saveGoals()
    }

    private func updateSavings(goal: DreamGoal, amount: Double) {
        guard amount != 0,
              let index = goals.firstIndex(where: { $0.id == goal.id }) else {
            return
        }

        let updatedAmount = goals[index].currentAmount + amount
        goals[index].currentAmount = max(updatedAmount, 0)
        saveGoals()
    }

    private func saveGoals() {
        StorageService.shared.saveGoals(goals)
    }

    private func loadGoals() {
        goals = StorageService.shared.loadGoals()
    }
}
