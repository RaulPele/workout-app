//
//  LogSetStepButton.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - LogSetStepButton
/// − or + on the focused field. Holding it down repeats.
struct LogSetStepButton: View {

    // MARK: - Properties
    let systemImage: String
    let action: () -> Void

    // MARK: - Body
    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .appFont(.headline)
                .foregroundStyle(.accent)
                .frame(width: 38)
                .frame(maxHeight: .infinity)
                .contentShape(.rect)
        }
        .buttonStyle(.borderless)
        .buttonRepeatBehavior(.enabled)
    }
}
