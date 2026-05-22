//
//  TotalSavingHeaderView.swift
//  DreamVault
//
//  Created by Byan Hasyif on 22/05/26.
//

import SwiftUI

struct TotalSavingHeaderView: View {

    let total: Double
    let target: Double
    let progress: Double
    let goalCount: Int
    let filterTitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("DreamVault")
                        .font(.system(.largeTitle, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)

                    Text("Track every dream, one saving at a time.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.74))
                }

                Spacer(minLength: 12)

                Image(systemName: "sparkles")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.16))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(filterTitle)
                    .font(.caption.weight(.semibold))
                    .textCase(.uppercase)
                    .foregroundStyle(Color(hex: "4ECDC4"))

                Text("Total Savings")
                    .font(.caption.weight(.semibold))
                    .textCase(.uppercase)
                    .foregroundStyle(.white.opacity(0.68))

                Text(currency(total))
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.72)
                    .lineLimit(1)
                    .foregroundStyle(.white)
            }

            VStack(spacing: 10) {
                ProgressView(value: progress)
                    .tint(Color(hex: "4ECDC4"))
                    .scaleEffect(x: 1, y: 1.35, anchor: .center)

                HStack {
                    summaryItem(title: "Goals", value: "\(goalCount)")
                    Spacer()
                    summaryItem(title: "Target", value: currency(target))
                    Spacer()
                    summaryItem(title: "Progress", value: "\(Int(progress * 100))%")
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
    }

    private func summaryItem(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2.weight(.semibold))
                .textCase(.uppercase)
                .foregroundStyle(.white.opacity(0.62))

            Text(value)
                .font(.footnote.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(.white)
        }
    }

    private func currency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "IDR"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "Rp0"
    }
}
