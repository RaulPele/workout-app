//
//  DragonView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - DragonView
/// The dragon, alive: he breathes, blinks and flickers, and sleeps when his heart is down to
/// embers. `size` is the square he stands in at his tallest. The room above him for jumps and
/// sparks reaches past it, so clip him only where he can't jump.
///
/// What he does is felt too: the phone rumbles with the hatch, the fire and the landings. He stops
/// while nobody can see him. With Reduce Motion he holds still and doesn't react.
struct DragonView: View {

    // MARK: - Properties
    let dragon: Dragon
    let size: CGFloat
    /// Played once for each new value, or when he first appears with one.
    var reaction: DragonReaction?
    /// The stage he was at before, to grow into `dragon`'s in front of the user: he hatches or
    /// evolves once he's had a moment to settle.
    var previousStage: DragonStage?
    /// Whether a tap pokes him.
    var isPokable = false
    /// Whether his moves are felt. Not for one who only decorates a card.
    var hasHaptics = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    @State private var animation = DragonAnimation()
    @State private var haptics = DragonHapticPlayer()
    @State private var isOnScreen = false
    @State private var isScrolledIntoView = true
    /// The look he holds still in, with Reduce Motion.
    @State private var heldDragon: Dragon?

    // MARK: - Computed Properties
    private var isVisible: Bool {
        isOnScreen && isScrolledIntoView && scenePhase != .background
    }

    private var isHoldingStill: Bool {
        reduceMotion && heldDragon == dragon
    }

    /// With Reduce Motion he shows up once he's still.
    private var isReady: Bool {
        animation.rive != nil && (!reduceMotion || heldDragon != nil)
    }

    /// With Reduce Motion he doesn't grow in front of anyone, he just has.
    private var isGrowing: Bool {
        previousStage != nil && previousStage != dragon.stage && !reduceMotion
    }

    private var firstLook: Dragon {
        guard isGrowing, let previousStage else { return dragon }
        return Dragon(stage: previousStage, heat: dragon.heat, outfit: dragon.outfit)
    }

    // MARK: - Body
    var body: some View {
        Color.clear
            .frame(width: size, height: size)
            .overlay(alignment: .bottom) {
                if animation.didFail {
                    DragonStillView(stage: dragon.stage, clothing: dragon.outfit.mainClothing)
                } else {
                    let side = size * DragonArtboard.side / DragonArtboard.standingSide
                    DragonCanvasView(animation: animation, isPaused: !isVisible || isHoldingStill)
                        .frame(width: side, height: side)
                        .mask { DragonEdgeFadeView(side: side) }
                        .offset(y: side * DragonArtboard.ground / DragonArtboard.side)
                        .opacity(isReady ? 1 : 0)
                        .animation(.easeOut(duration: 0.2), value: isReady)
                }
            }
            .allowsHitTesting(isPokable && !reduceMotion)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(dragon.accessibilityLabel)
            .accessibilityAddTraits(.isImage)
            .onAppear { isOnScreen = true }
            .onDisappear {
                isOnScreen = false
                haptics.stop()
            }
            .onScrollVisibilityChange(threshold: 0.05) { isScrolledIntoView = $0 }
            .task {
                await animation.load(firstLook)
            }
            .task(id: animation.rive != nil) {
                await greet()
            }
            .task(id: animation.rive != nil) {
                guard isPokable, hasHaptics else { return }
                await animation.onPoke {
                    // A poke doesn't interrupt what he's doing, on screen or in the hand.
                    if !haptics.isPlaying {
                        haptics.play(.poke)
                    }
                }
            }
            .task(id: HoldRequest(dragon: dragon, canMove: animation.rive != nil && isVisible && reduceMotion)) {
                await holdStill()
            }
            .onChange(of: dragon) { _, dragon in
                animation.update(to: dragon)
            }
            .onChange(of: reaction) { _, reaction in
                if let reaction, !reduceMotion {
                    play(reaction)
                }
            }
    }

    // MARK: - Private Methods
    /// Catches up with whatever changed while he was loading, grows if he has to, and plays the
    /// reaction he came with once he's had a moment to settle.
    private func greet() async {
        guard animation.rive != nil else { return }
        if hasHaptics, !reduceMotion, isGrowing || reaction != nil {
            haptics.prepare()
        }
        if isGrowing {
            try? await Task.sleep(for: .seconds(0.8))
            guard !Task.isCancelled else { return }
        }
        animation.update(to: dragon)
        if isGrowing, hasHaptics, let previousStage,
           let score = DragonHapticScore.growth(from: previousStage, to: dragon.stage) {
            haptics.play(score)
        }
        guard let reaction, !reduceMotion else { return }
        try? await Task.sleep(for: .seconds(0.4))
        if !Task.isCancelled {
            play(reaction)
        }
    }

    private func play(_ reaction: DragonReaction) {
        animation.play(reaction)
        if hasHaptics {
            haptics.play(.move(reaction.move, at: dragon.stage))
        }
    }

    /// With Reduce Motion, lets a new look blend in and then stops him there.
    private func holdStill() async {
        guard reduceMotion, animation.rive != nil, isVisible, heldDragon != dragon else { return }
        try? await Task.sleep(for: .seconds(0.6))
        if !Task.isCancelled {
            heldDragon = dragon
        }
    }
}

// MARK: - DragonArtboard
/// The Rive artboard's measures: a 640-point square, with him standing near the bottom.
private enum DragonArtboard {
    static let side: CGFloat = 640
    /// The square around the young dragon, the tallest. Smaller stages take up less of it, so he
    /// grows from one to the next.
    static let standingSide: CGFloat = 465
    /// Under his feet.
    static let ground: CGFloat = 10
    /// The bottom strip his shadow fades out over.
    static let groundFade: CGFloat = 18
}

// MARK: - DragonEdgeFadeView
/// Fades out the artboard's bottom edge, which would cut his shadow off in a straight line, and
/// its lower corners, which would do the same to the light he hatches in.
private struct DragonEdgeFadeView: View {
    let side: CGFloat

    var body: some View {
        ZStack(alignment: .top) {
            RadialGradient(colors: [.black, .clear], center: .center, startRadius: side * 0.5, endRadius: side * 0.62)
            Color.black
                .frame(height: side / 2)
        }
        .mask {
            VStack(spacing: 0) {
                Color.black
                LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: side * DragonArtboard.groundFade / DragonArtboard.side)
            }
        }
    }
}

// MARK: - HoldRequest
/// When he has to be stopped again: for a new look, or once he can be seen.
private struct HoldRequest: Equatable {
    let dragon: Dragon
    let canMove: Bool
}

// MARK: - DragonOutfit
private extension DragonOutfit {
    /// What a still image shows of it: his headwear first.
    var mainClothing: DragonClothing? {
        DragonClothing.allCases.first { wears($0) }
    }
}

// MARK: - Previews
#Preview("Stages") {
    VStack(spacing: 40) {
        ForEach([DragonStage.egg, .hatchling, .young]) { stage in
            DragonView(dragon: Dragon(stage: stage, heat: StreakHeat(value: 66)), size: 160, isPokable: true)
        }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.appBackground)
}

#Preview("Heat") {
    LazyVGrid(columns: [GridItem(), GridItem()], spacing: 40) {
        ForEach([8, 25, 50, 66, 85, 100], id: \.self) { heat in
            DragonView(dragon: Dragon(stage: .young, heat: StreakHeat(value: heat)), size: 150)
        }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.appBackground)
}
