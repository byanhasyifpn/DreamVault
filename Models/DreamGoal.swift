//
//  DreamGoal.swift
//  DreamVault
//
//  Created by Byan Hasyif on 22/05/26.
//

import Foundation

enum SavingsCategory: String, CaseIterable, Codable, Identifiable {
    case travel = "Travel"
    case home = "Home"
    case gadget = "Gadget"
    case vehicle = "Vehicle"
    case education = "Education"
    case lifestyle = "Lifestyle"
    case emergency = "Emergency"
    case other = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .travel: "airplane"
        case .home: "house.fill"
        case .gadget: "laptopcomputer"
        case .vehicle: "car.fill"
        case .education: "graduationcap.fill"
        case .lifestyle: "sparkles"
        case .emergency: "cross.case.fill"
        case .other: "star.fill"
        }
    }
}

struct DreamGoal: Identifiable, Codable {
    let id: UUID
    var title: String
    var targetAmount: Double
    var currentAmount: Double
    var deadline: Date
    var icon: String
    var colorHex: String
    var category: SavingsCategory

    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(currentAmount / targetAmount, 1)
    }

    var remainingAmount: Double {
        max(targetAmount - currentAmount, 0)
    }

    init(
        id: UUID = UUID(),
        title: String,
        targetAmount: Double,
        currentAmount: Double = 0,
        deadline: Date,
        icon: String,
        colorHex: String,
        category: SavingsCategory = .other
    ) {
        self.id = id
        self.title = title
        self.targetAmount = targetAmount
        self.currentAmount = currentAmount
        self.deadline = deadline
        self.icon = icon
        self.colorHex = colorHex
        self.category = category
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case targetAmount
        case currentAmount
        case deadline
        case icon
        case colorHex
        case category
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        targetAmount = try container.decode(Double.self, forKey: .targetAmount)
        currentAmount = try container.decode(Double.self, forKey: .currentAmount)
        deadline = try container.decode(Date.self, forKey: .deadline)
        icon = try container.decode(String.self, forKey: .icon)
        colorHex = try container.decode(String.self, forKey: .colorHex)
        category = try container.decodeIfPresent(SavingsCategory.self, forKey: .category) ?? .other
    }
}
