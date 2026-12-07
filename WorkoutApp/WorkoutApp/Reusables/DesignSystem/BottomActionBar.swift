//
//  BottomActionBar.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - BottomActionBar
/// A primary button pinned to the bottom of a screen via `safeAreaInset`,
/// over a fade so scrolling content slips under it.
struct BottomActionBar: View {

    // MARK: - Properties
    let title: String
    let action: () -> Void

    // MARK: - Body
    var body: some View {
        Button(title, action: action)
            .buttonStyle(.filled)
            .padding(.horizontal)
            .padding(.top, 24)
            .padding(.bottom, 8)
            .background {
                LinearGradient(
                    stops: [
                        .init(color: Color.appBackground.opacity(0), location: 0),
                        .init(color: Color.appBackground, location: 0.45)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
    }
}

// MARK: - Previews
#Preview {
    ScrollView {
        VStack(spacing: 10) {
            ForEach(0..<12) { index in
                Text("Exercise \(index + 1)")
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)
                    .cardStyle()
            }
        }
        .padding()
    }
    .background(Color.appBackground)
    .safeAreaInset(edge: .bottom) {
        BottomActionBar(title: "Add 3 Exercises") {}
    }
}
