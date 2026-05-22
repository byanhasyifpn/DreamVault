//
//  GoalCardView.swift
//  DreamVault
//
//  Created by Byan Hasyif on 22/05/26.
//

import SwiftUI

struct GoalCardView: View {

    let goal: DreamGoal

    private var accentColor: Color {
        Color(hex: goal.colorHex)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(accentColor.opacity(0.22))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.white.opacity(0.16), lineWidth: 1)
                        )

                    Image(systemName: goal.icon)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(accentColor)
                }
                .frame(width: 54, height: 54)

                VStack(alignment: .leading, spacing: 7) {
                    Text(goal.title)
                        .font(.headline.weight(.semibold))
                        .lineLimit(1)
                        .foregroundStyle(.white)

                    HStack(spacing: 6) {
                        Label(goal.category.rawValue, systemImage: goal.category.icon)
                            .font(.caption.weight(.bold))
                            .lineLimit(1)
                            .foregroundStyle(accentColor)

                        Text("Saved \(currency(goal.currentAmount))")
                            .font(.subheadline)
                            .lineLimit(1)
                            .foregroundStyle(.white.opacity(0.70))
                    }
                }

                Spacer(minLength: 8)

                ProgressRingView(
                    progress: goal.progress,
                    color: accentColor
                )
            }

            VStack(spacing: 8) {
                ProgressView(value: goal.progress)
                    .tint(accentColor)
                    .scaleEffect(x: 1, y: 1.25, anchor: .center)

                HStack {
                    Text("Target \(currency(goal.targetAmount))")
                    Spacer()
                    Text(goal.progress >= 1 ? "Complete" : "Left \(currency(goal.remainingAmount))")
                }
                .font(.caption.weight(.medium))
                .foregroundStyle(.white.opacity(0.66))
            }
        }
        .padding(16)
        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .glassCard()
    }

    private func currency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "IDR"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "Rp0"
    }
}
