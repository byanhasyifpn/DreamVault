//
//  StorageService.swift
//  DreamVault
//
//  Created by Byan Hasyif on 22/05/26.
//

import Foundation

final class StorageService {

    static let shared = StorageService()

    private let key = "dream_goals"

    func saveGoals(_ goals: [DreamGoal]) {
        do {
            let data = try JSONEncoder().encode(goals)
            UserDefaults.standard.set(data, forKey: key)
        } catch {
            print("Save error: \(error)")
        }
    }

    func loadGoals() -> [DreamGoal] {
        guard let data = UserDefaults.standard.data(forKey: key) else {
            return []
        }

        do {
            return try JSONDecoder().decode([DreamGoal].self, from: data)
        } catch {
            print("Load error: \(error)")
            return []
        }
    }
}
