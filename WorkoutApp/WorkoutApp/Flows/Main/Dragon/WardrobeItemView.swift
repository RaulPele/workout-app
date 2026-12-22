//
//  WardrobeItemView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - WardrobeItemView
/// One thing to wear, shown on the dragon at his current stage. A tap puts it on or takes it off;
/// a locked one says what unlocks it.
struct WardrobeItemView: View {

    // MARK: - Properties
    let stage: DragonStage
    let item: WardrobeItem
    let onTap: () -> Void

    // MARK: - Body
    var body: some View {
        if item.isLocked {
            WardrobeItemLabelView(stage: stage, item: item)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(item.clothing.title)
                .accessibilityValue(item.accessibilityValue)
        } else {
            Button(action: onTap) {
                WardrobeItemLabelView(stage: stage, item: item)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(item.clothing.title)
            .accessibilityValue(item.accessibilityValue)
            .accessibilityHint(item.isWorn ? "Takes it off" : "Puts it on")
            .accessibilityAddTraits(item.isWorn ? [.isButton, .isSelected] : .isButton)
        }
    }
}

// MARK: - WardrobeItemLabelView
private struct WardrobeItemLabelView: View {
    let stage: DragonStage
    let item: WardrobeItem

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)

        VStack(spacing: 4) {
            DragonStillView(stage: stage, clothing: item.clothing)
                .frame(height: 80)
                .saturation(item.isLocked ? 0 : 1)
                .opacity(item.isLocked ? 0.35 : 1)
                .overlay {
                    if item.isLocked {
                        Image(systemName: "lock.fill")
                            .font(.title3)
                            .foregroundStyle(.textPrimary)
                    }
                }

            Text(item.clothing.title)
                .appFont(.body)
                .fontWeight(.semibold)
                .foregroundStyle(.textPrimary)

            Text(item.caption)
                .appFont(.caption)
                .foregroundStyle(item.isWorn ? Color.textAccent : Color.textSecondary)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 4)
        .padding(.top, 8)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.surfaceRaised, in: shape)
        .overlay {
            shape.strokeBorder(item.isWorn ? Color.accent : Color.border, lineWidth: item.isWorn ? 2 : 1)
        }
        .contentShape(shape)
    }
}
