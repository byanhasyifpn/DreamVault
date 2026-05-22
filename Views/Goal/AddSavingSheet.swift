//
//  AddSavingSheet.swift
//  DreamVault
//
//  Created by Byan Hasyif on 22/05/26.
//

import SwiftUI

enum SavingTransactionType: String, CaseIterable, Identifiable {
    case saving = "Saving"
    case expense = "Expense"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .saving: "plus"
        case .expense: "minus"
        }
    }

    var title: String {
        switch self {
        case .saving: "Add progress"
        case .expense: "Record expense"
        }
    }

    var message: String {
        switch self {
        case .saving: "Record the amount you saved today."
        case .expense: "Subtract money used from this dream's balance."
        }
    }
}

struct AddSavingSheet: View {

    @Environment(\.dismiss) private var dismiss

    @State private var amount = ""
    @State private var transactionType: SavingTransactionType = .saving

    let accentColor: Color
    let currentBalance: Double
    let onSave: (SavingTransactionType, Double) -> Void

    private var amountValue: Double {
        Double(amount) ?? 0
    }

    private var canSave: Bool {
        amountValue > 0 && (transactionType == .saving || amountValue <= currentBalance)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GlassBackgroundView()

                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(transactionType.title)
                            .font(.system(.title, design: .rounded).weight(.bold))
                            .foregroundStyle(.white)

                        Text(transactionType.message)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.72))
                    }

                    transactionPicker
                    amountField

                    if transactionType == .expense && amountValue > currentBalance {
                        Label("Expense can't be higher than current savings.", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color(hex: "FFD166"))
                    }

                    Button {
                        onSave(transactionType, amountValue)
                        HapticService.notifySuccess()
                        dismiss()
                    } label: {
                        Label(transactionType == .saving ? "Save Progress" : "Save Expense", systemImage: transactionType.icon)
                            .primaryActionStyle()
                            .opacity(canSave ? 1 : 0.45)
                    }
                    .disabled(!canSave)

                    Spacer()
                }
                .padding(18)
            }
            .navigationTitle("Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(.white)
                }
            }
        }
    }

    private var transactionPicker: some View {
        HStack(spacing: 8) {
            ForEach(SavingTransactionType.allCases) { type in
                Button {
                    transactionType = type
                } label: {
                    Label(type.rawValue, systemImage: type.icon)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(transactionType == type ? accentColor.readableForeground : .white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(transactionType == type ? accentColor : Color.white.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.white.opacity(transactionType == type ? 0.46 : 0.14), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .glassCard()
    }

    private var amountField: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Amount")
                .font(.caption.weight(.bold))
                .textCase(.uppercase)
                .foregroundStyle(.white.opacity(0.68))

            HStack(spacing: 10) {
                Text("Rp")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.78))

                TextField("", text: $amount, prompt: Text(transactionType == .saving ? "250000" : "50000").foregroundStyle(Color.placeholderText))
                    .keyboardType(.numberPad)
                    .foregroundStyle(.white)
                    .tint(accentColor)
            }
            .padding(16)
            .background(Color.fieldBackground)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color.fieldBorder, lineWidth: 1)
            )
        }
        .padding(16)
        .glassCard()
    }
}
