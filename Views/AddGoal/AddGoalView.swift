//
//  AddGoalView.swift
//  DreamVault
//
//  Created by Byan Hasyif on 22/05/26.
//

import SwiftUI

struct AddGoalView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var targetAmount = ""
    @State private var selectedCategory: SavingsCategory = .travel
    @State private var selectedColorHex = "4ECDC4"
    @State private var customColor = Color(hex: "4ECDC4")

    private let colors = ["4ECDC4", "FF6B6B", "FFD166", "A6E22E", "5DADEC", "F78FB3", "C7F9CC", "B8C0FF"]

    var onSave: (DreamGoal) -> Void

    private var selectedColor: Color {
        Color(hex: selectedColorHex)
    }

    private var targetValue: Double {
        Double(targetAmount) ?? 0
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && targetValue > 0
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GlassBackgroundView()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        header
                        titleSection
                        targetSection
                        categorySection
                        colorSection
                        createButton
                    }
                    .padding(18)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("New Dream")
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

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Shape the goal")
                .font(.system(.title, design: .rounded).weight(.bold))
                .foregroundStyle(.white)

            Text("Give it a name, category, and color so it feels easy to recognize later.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 8)
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            fieldLabel("Dream Title")

            TextField("", text: $title, prompt: Text("Trip to Japan").foregroundStyle(Color.placeholderText))
                .textInputAutocapitalization(.words)
                .fieldStyle(accentColor: selectedColor)
        }
        .padding(16)
        .glassCard()
    }

    private var targetSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            fieldLabel("Target Amount")

            HStack(spacing: 10) {
                Text("Rp")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.78))

                TextField("", text: $targetAmount, prompt: Text("10000000").foregroundStyle(Color.placeholderText))
                    .keyboardType(.numberPad)
                    .foregroundStyle(.white)
                    .tint(selectedColor)
            }
            .fieldContainer()
        }
        .padding(16)
        .glassCard()
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            fieldLabel("Category")

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 10)], spacing: 10) {
                ForEach(SavingsCategory.allCases) { category in
                    Button {
                        selectedCategory = category
                    } label: {
                        Label(category.rawValue, systemImage: category.icon)
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.82)
                            .foregroundStyle(selectedCategory == category ? selectedColor.readableForeground : .white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                            .background(selectedCategory == category ? selectedColor : Color.white.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(Color.white.opacity(selectedCategory == category ? 0.45 : 0.14), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .glassCard()
    }

    private var colorSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            fieldLabel("Color")

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 44), spacing: 12)],
                spacing: 12
            ) {
                ForEach(colors, id: \.self) { colorHex in
                    Button {
                        selectedColorHex = colorHex
                        customColor = Color(hex: colorHex)
                    } label: {
                        colorSwatch(
                            Color(hex: colorHex),
                            isSelected: selectedColorHex == colorHex
                        )
                    }
                    .buttonStyle(.plain)
                }

                ColorPicker("", selection: $customColor, supportsOpacity: false)
                    .labelsHidden()
                    .frame(width: 38, height: 38)
                    .onChange(of: customColor) { _, newColor in
                        selectedColorHex = newColor.hexString
                    }
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.5), lineWidth: 2)
                    )
            }

            Text("Custom color is adjusted for readable icons and labels.")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.66))
        }
        .padding(16)
        .glassCard()
    }

    private var createButton: some View {
        Button {
            saveGoal()
        } label: {
            Label("Create Dream", systemImage: "checkmark")
                .primaryActionStyle()
                .opacity(canSave ? 1 : 0.45)
        }
        .disabled(!canSave)
        .padding(.top, 4)
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.bold))
            .textCase(.uppercase)
            .foregroundStyle(.white.opacity(0.68))
    }

    private func colorSwatch(_ color: Color, isSelected: Bool) -> some View {
        Circle()
            .fill(color)
            .frame(width: 34, height: 34)
            .overlay(Circle().stroke(Color.black.opacity(0.24), lineWidth: 1))
            .overlay(Circle().stroke(Color.white, lineWidth: isSelected ? 3 : 0))
            .shadow(color: color.opacity(isSelected ? 0.42 : 0), radius: 8, x: 0, y: 4)
    }

    private func saveGoal() {
        guard canSave else { return }

        let goal = DreamGoal(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            targetAmount: targetValue,
            deadline: .now,
            icon: selectedCategory.icon,
            colorHex: selectedColorHex,
            category: selectedCategory
        )

        onSave(goal)
        dismiss()
    }
}
private extension View {
    func fieldStyle(accentColor: Color) -> some View {
        self
            .foregroundStyle(.white)
            .tint(accentColor)
            .fieldContainer()
    }

    func fieldContainer() -> some View {
        self
            .padding(16)
            .background(Color.fieldBackground)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color.fieldBorder, lineWidth: 1)
            )
    }
}

