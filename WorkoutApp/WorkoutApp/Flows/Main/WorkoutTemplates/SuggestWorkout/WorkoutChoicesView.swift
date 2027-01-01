//
//  WorkoutChoicesView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - WorkoutChoicesView
/// Everything there is to choose before asking for a workout, on one screen.
struct WorkoutChoicesView: View {

    // MARK: - Properties
    let viewModel: SuggestWorkoutViewModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        let isLargeText = dynamicTypeSize.isAccessibilitySize

        ScrollView {
            VStack(spacing: 12) {
                WorkoutChoiceCardView(title: "What to train") {
                    FlowLayout {
                        ForEach(WorkoutFocus.readyMade, id: \.self) { focus in
                            ChipView(title: focus.title, isSelected: viewModel.choices.focus == focus) {
                                viewModel.handleFocusTapped(focus)
                            }
                        }

                        ChipView(title: viewModel.musclesTitle, isSelected: !viewModel.pickedMuscles.isEmpty) {
                            viewModel.open(.muscles)
                        }
                        .accessibilityHint("Opens the muscles")
                    }
                }

                WorkoutChoiceCardView(title: "How long", unit: isLargeText ? nil : "minutes") {
                    SegmentedChipsView(
                        options: WorkoutChoices.minuteChoices,
                        title: { isLargeText ? "\($0) min" : "\($0)" },
                        spokenTitle: { "\($0) minutes" },
                        selection: viewModel.choices.minutes,
                        onSelect: viewModel.handleMinutesTapped
                    )
                }

                WorkoutChoiceCardView(title: "Goal") {
                    SegmentedChipsView(
                        options: WorkoutGoal.allCases,
                        title: \.displayName,
                        spokenTitle: \.displayName,
                        selection: viewModel.choices.goal,
                        onSelect: viewModel.handleGoalTapped
                    )

                    Text(viewModel.choices.goal.caption)
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                }

                VStack(spacing: 0) {
                    ValueRowView(title: "Equipment", value: viewModel.equipment.summary) {
                        viewModel.open(.equipment)
                    }
                    Rectangle()
                        .fill(Color.border)
                        .frame(height: 1)
                        .accessibilityHidden(true)
                    ValueRowView(title: "Avoid", value: viewModel.avoidSummary) {
                        viewModel.open(.avoid)
                    }
                }
                .cardStyle(cornerRadius: CardStyle.compactCornerRadius, padding: EdgeInsets())

                if isLargeText, let notice = viewModel.notice {
                    SuggestWorkoutNoticeView(notice: notice, onAction: viewModel.handleNoticeActionTapped)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                // Pinned, so a disabled button never goes without its reason. Large text would fill the screen.
                if !isLargeText, let notice = viewModel.notice {
                    SuggestWorkoutNoticeView(notice: notice, onAction: viewModel.handleNoticeActionTapped)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                Button("Suggest Workout", action: viewModel.handleSuggestTapped)
                    .buttonStyle(.filled)
                    .disabled(!viewModel.canSuggest)
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 8)
            .bottomFadeBackground()
        }
        .animation(.snappy, value: viewModel.notice)
        .onChange(of: viewModel.notice) { _, notice in
            guard let notice else { return }
            AccessibilityNotification.Announcement("\(notice.title). \(notice.message)").post()
        }
    }
}
