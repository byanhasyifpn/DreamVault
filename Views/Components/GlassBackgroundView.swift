//
//  GlassBackgroundView.swift
//  DreamVault
//
//  Created by Byan Hasyif on 22/05/26.
//

import SwiftUI

struct GlassBackgroundView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 7/255, green: 13/255, blue: 24/255),
                    Color(red: 18/255, green: 40/255, blue: 45/255),
                    Color(red: 47/255, green: 30/255, blue: 48/255),
                    Color(red: 11/255, green: 16/255, blue: 30/255)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            LinearGradient(
                colors: [
                    Color.white.opacity(0.08),
                    Color.clear,
                    Color.black.opacity(0.20)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            RadialGradient(
                colors: [Color(hex: "4ECDC4").opacity(0.24), Color.clear],
                center: .topTrailing,
                startRadius: 40,
                endRadius: 360
            )

            RadialGradient(
                colors: [Color(hex: "FF6B6B").opacity(0.16), Color.clear],
                center: .bottomLeading,
                startRadius: 20,
                endRadius: 300
            )
        }
        .ignoresSafeArea()
    }
}
