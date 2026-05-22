//
//  GoalDetailView.swift
//  DreamVault
//
//  Created by Byan Hasyif on 22/05/26.
//

import SwiftUI

struct GoalDetailView: View {

    @Binding var goal: DreamGoal
    let onTransaction: (SavingTransactionType, Double) -> Void
    let onDelete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var showSheet = false
    @State private var showDeleteConfirmation = false
    @State private var showCompletionPopup = false

    private var accentColor: Color {
        Color(hex: goal.colorHex)
    }

    var body: some View {
        ZStack {
            GlassBackgroundView()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    heroCard
                    statsGrid
                    actionButtons
                }
                .padding(18)
                .padding(.bottom, 24)
            }

            if showCompletionPopup {
                CompletionPopupView(color: accentColor)
                    .frame(width: 132, height: 132)
                    .transition(.scale(scale: 0.72).combined(with: .opacity))
                    .allowsHitTesting(false)
                    .zIndex(1)
            }
        }
        .navigationTitle(goal.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    Image(systemName: "trash")
                }
                .tint(Color(hex: "FF6B6B"))
                .accessibilityLabel("Delete dream")
            }
        }
        .alert("Delete this dream?", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                onDelete()
                dismiss()
            }
        } message: {
            Text("This removes the saving goal from DreamVault.")
        }
        .sheet(isPresented: $showSheet) {
            AddSavingSheet(accentColor: accentColor, currentBalance: goal.currentAmount) { type, amount in
                onTransaction(type, amount)
            }
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
        .onChange(of: goal.progress) { oldValue, newValue in
            if oldValue < 1 && newValue >= 1 {
                triggerCompletionPopup()
            }
        }
    }

    private var heroCard: some View {
        VStack(spacing: 22) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(accentColor.opacity(0.20))
                    .frame(width: 88, height: 88)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(Color.white.opacity(0.20), lineWidth: 1)
                    )

                Image(systemName: goal.icon)
                    .font(.system(size: 38, weight: .semibold))
                    .foregroundStyle(accentColor)
            }

            ProgressRingView(progress: goal.progress, color: accentColor)
                .scaleEffect(goal.progress >= 1 ? 2.4 : 2.25)
                .animation(.spring(response: 0.45, dampingFraction: 0.72), value: goal.progress >= 1)
            .frame(height: 150)

            VStack(spacing: 8) {
                Text(goal.title)
                    .font(.system(.title, design: .rounded).weight(.bold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)

                Text(goal.progress >= 1 ? "Target funded. Vault sealed." : "\(Int(goal.progress * 100))% of the target is funded")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.72))
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .glassCard()
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            statCard(title: "Saved", value: currency(goal.currentAmount), icon: "banknote.fill")
            statCard(title: "Target", value: currency(goal.targetAmount), icon: "flag.fill")
            statCard(title: "Remaining", value: currency(goal.remainingAmount), icon: "arrow.up.right")
            statCard(title: "Category", value: goal.category.rawValue, icon: goal.category.icon)
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                showSheet = true
            } label: {
                Label("Record Transaction", systemImage: "plus.forwardslash.minus")
                    .primaryActionStyle()
            }

            Button(role: .destructive) {
                showDeleteConfirmation = true
            } label: {
                Label("Delete Dream", systemImage: "trash")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Color(hex: "FF6B6B"))
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Color.white.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.white.opacity(0.16), lineWidth: 1)
                    )
            }
        }
    }

    private func statCard(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.headline.weight(.semibold))
                .foregroundStyle(accentColor)
                .frame(width: 34, height: 34)
                .background(Color.white.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption.weight(.bold))
                    .textCase(.uppercase)
                    .foregroundStyle(.white.opacity(0.62))

                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(.white)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
    }

    private func triggerCompletionPopup() {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.72)) {
            showCompletionPopup = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            withAnimation(.easeOut(duration: 0.22)) {
                showCompletionPopup = false
            }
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

private struct CompletionPopupView: View {
    let color: Color

    @State private var rotateSeal = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.black.opacity(0.34))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                )

            Circle()
                .stroke(color.opacity(0.22), lineWidth: 18)
                .scaleEffect(pulse ? 1.08 : 0.86)
                .opacity(pulse ? 0.15 : 0.55)
                .padding(18)

            Circle()
                .trim(from: 0.08, to: 0.86)
                .stroke(
                    AngularGradient(colors: [Color.white.opacity(0.0), color, Color.white.opacity(0.85), color], center: .center),
                    style: StrokeStyle(lineWidth: 4, lineCap: .round)
                )
                .rotationEffect(.degrees(rotateSeal ? 360 : 0))
                .padding(18)

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(color)
                .shadow(color: color.opacity(0.55), radius: 12, x: 0, y: 0)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.25).repeatForever(autoreverses: true)) {
                pulse = true
            }
            withAnimation(.linear(duration: 5).repeatForever(autoreverses: false)) {
                rotateSeal = true
            }
        }
    }
}
