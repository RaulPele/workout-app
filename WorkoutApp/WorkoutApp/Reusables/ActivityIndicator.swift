//
//  ActivityIndicator.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.04.2023.
//

import SwiftUI

// MARK: - ActivityIndicator
/// A circular spinner. Compiled into both the iPhone and Watch targets.
struct ActivityIndicator: View {

    // MARK: - Properties
    var color: Color = .textPrimary
    var scale: CGFloat = 1

    // MARK: - Body
    var body: some View {
        ProgressView()
            .progressViewStyle(.circular)
            .tint(color)
            .scaleEffect(scale)
    }
}

// MARK: - Previews
#if DEBUG
#Preview {
    ZStack {
        Color.appBackground
            .ignoresSafeArea()
        ActivityIndicator()
    }
}
#endif
