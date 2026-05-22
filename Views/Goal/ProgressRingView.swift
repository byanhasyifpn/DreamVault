//
//  ProgressRingView.swift
//  DreamVault
//
//  Created by Byan Hasyif on 22/05/26.
//

import SwiftUI

struct ProgressRingView: View {

    let progress: Double
    let color: Color

    private var clampedProgress: Double {
        min(progress, 1)
    }

    var body: some View {
        ZStack {

            Circle()
                .stroke(Color.white.opacity(0.12), lineWidth: 8)

            Circle()
                .trim(from: 0, to: clampedProgress)
                .stroke(
                    AngularGradient(
                        colors: [
                            color.opacity(0.7),
                            color,
                            Color.white.opacity(0.9),
                            color
                        ],
                        center: .center
                    ),
                    style: StrokeStyle(
                        lineWidth: 8,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(
                    .spring(response: 0.45, dampingFraction: 0.82),
                    value: progress
                )

            Text("\(Int(clampedProgress * 100))%")
                .font(.caption.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(.white)
        }
        .frame(width: 62, height: 62)

    }
}
