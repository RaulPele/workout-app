//
//  ActionButtonLabel.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 19.12.2026.
//

import SwiftUI

// MARK: - ActionButtonLabel
/// The label both action button styles share. It fills the button's width, so buttons that share a
/// row come out the same size.
struct ActionButtonLabel<Label: View>: View {

    // MARK: - Properties
    let label: Label

    // MARK: - Body
    var body: some View {
        label
            .appFont(.headline)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }
}
