//
//  DeveloperMomentOptionsView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

#if DEBUG
import SwiftUI

// MARK: - DeveloperMomentOptionsView
/// "Replay a moment" options: the dragon's own moments, then every achievement.
struct DeveloperMomentOptionsView: View {

    // MARK: - Properties
    @Binding var selection: DeveloperMoment

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            DeveloperMomentChipsView(title: "Dragon", moments: DeveloperMoment.dragonMoments, selection: $selection)
            DeveloperMomentChipsView(title: "Achievements", moments: DeveloperMoment.achievementMoments, selection: $selection)
        }
    }
}

// MARK: - DeveloperMomentChipsView
private struct DeveloperMomentChipsView: View {
    let title: String
    let moments: [DeveloperMoment]
    @Binding var selection: DeveloperMoment

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .appFont(.headline)
                .foregroundStyle(.textPrimary)

            FlowLayout {
                ForEach(moments) { moment in
                    ChipView(title: moment.title, isSelected: selection == moment) {
                        selection = moment
                    }
                }
            }
        }
    }
}

// MARK: - Previews
#Preview {
    @Previewable @State var selection = DeveloperMoment.hatch
    DeveloperMomentOptionsView(selection: $selection)
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
#endif
