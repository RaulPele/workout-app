//
//  DragonCanvasView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import RiveRuntime
import SwiftUI

// MARK: - DragonCanvasView
/// Draws a loaded dragon's artboard. RiveRuntime has its own `Color`, `Image` and `Font`, so this
/// is the only view that imports it.
struct DragonCanvasView: View {

    // MARK: - Properties
    let animation: DragonAnimation
    let isPaused: Bool

    // MARK: - Body
    var body: some View {
        if let rive = animation.rive {
            RiveUIViewRepresentable(rive: rive)
                .paused(isPaused)
        }
    }
}
