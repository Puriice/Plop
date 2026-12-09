//
//  FeedbackView.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 23/11/2569 BE.
//

import SwiftData
import SwiftUI

struct FeedbackView: View {
    private enum EditingMode {
        case startedAt, endedAt, duration
    }
    
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(SettingService.self) private var settings

    @State private var viewModel: FeedbackViewModel
    @State private var isPresent: Bool = false
    @State private var editingMode: EditingMode = .startedAt
    @State private var saveCount = 0
    var back: () -> Void = {}

    init(session: Session, back: @escaping () -> Void = {}) {
        self.viewModel = FeedbackViewModel(session)
        self.back = back
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(spacing: Theme.Spacing.logSection) {
            VStack(spacing: Theme.Spacing.tight) {
                Text("You were in for")
                    .textStyle(.groupHeader)
                Text(viewModel.duration)
                    .textStyle(.durationHero)
                    .overlay(alignment: .bottomTrailing) {
                        Button("Edit", systemImage: "pencil") {
                            isPresent = true
                        }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.plain)
                        .alignmentGuide(.trailing) { d in d[.leading] - 8 }
                        .alignmentGuide(.bottom) { d in d[.bottom] + 12 }
                    }
                Text(viewModel.timeline)
                    .textStyle(.rowMeta)
            }
            Form {
                Section {
                    HStack {
                        ForEach(Feel.allCases) { feel in
                            Chip(
                                feel.rawValue,
                                isSelected: viewModel.isSelect(feel),
                                selectedForeground: feel.Foreground(),
                                selectedBackground: feel.Background()
                            ) {
                                viewModel.setFeel(feel)
                            }
                        }
                    }
                } header: {
                    Text("How did it go?")
                        .textStyle(.section)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(
                    EdgeInsets(
                        top: 0,
                        leading: 1,
                        bottom: Theme.Spacing.rowH,
                        trailing: 1
                    )
                )

                Section {
                    HStack {
                        ForEach(Bristol.allCases) { type in
                            Chip(
                                String(type.rawValue),
                                isSelected: viewModel.isSelect(type),
                                selectedForeground: type.Foreground(),
                                selectedBackground: type.Background()
                            ) {
                                viewModel.setType(type)
                            }
                            .aspectRatio(1, contentMode: .fit)
                        }
                    }
                } header: {
                    HStack {
                        Text("Type")
                            .textStyle(.section)
                        Spacer()
                        Text(viewModel.bristolType)
                    }
                }
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(
                    EdgeInsets(
                        top: 0,
                        leading: 1,
                        bottom: Theme.Spacing.rowH,
                        trailing: 1
                    )
                )

                Section {
                    TextField(
                        "Coffee this morning, spicy dinner...",
                        text: $viewModel.note,
                        axis: .vertical
                    )
                    .padding()
                    .lineLimit(3...5)
                    .clipShape(
                        RoundedRectangle(cornerRadius: Theme.Radius.badge)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.Radius.badge)
                            .stroke(Theme.Colors.border, lineWidth: 1)
                    )
                } header: {
                    Text("Note")
                        .textStyle(.section)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(
                    EdgeInsets(
                        top: 0,
                        leading: 1,
                        bottom: Theme.Spacing.rowH,
                        trailing: 1
                    )
                )
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.immediately)
            .contentMargins(0)
            .hapticFeedback(.selection, trigger: viewModel.feel)
            .hapticFeedback(.selection, trigger: viewModel.type)
            Spacer()
            Button("Save session", role: .confirm) {
                saveCount += 1
                viewModel.save()
                if viewModel.draft {
                    viewModel.insert(context: context)
                } else {
                    dismiss()
                }
                settings.refreshReminder(
                    hasLoggedToday: Session.hasLogged(in: context)
                )
                back()
            }
            .buttonStyle(.plop(.mint))
            .hapticFeedback(.success, trigger: saveCount)
        }
        .appBackground()
        .navigationTitle("Feedback")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .cancel) {
                    dismiss()
                } label: {
                    if viewModel.draft {
                        Text("Back")
                            .textStyle(.link)
                            .fixedSize()
                    } else {
                        Text("Cancel")
                            .textStyle(.link)
                            .fixedSize()
                    }
                }
                .buttonStyle(.plain)
            }
            .sharedBackgroundVisibility(.hidden)
        }
        .navigationBarBackButtonHidden(true)
        .padding(.horizontal, Theme.Spacing.screenH)
        .padding(.top, Theme.Spacing.screenTop)
        .sheet(isPresented: $isPresent) {
            let seconds = switch editingMode {
            case .startedAt:
                Binding(get: { viewModel.startedAt.secondsOfDay }, set: viewModel.setStartTime)
            case .endedAt:
                $viewModel.endSecondsOfDay
            case .duration:
                $viewModel.pauseDuration
            }
            VStack {
                HStack(spacing: Theme.Spacing.group) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.tight) {
                        Text("Started at")
                        Chip(
                            viewModel.formatDate(viewModel.startedAt),
                            isSelected: editingMode == .startedAt
                        ) {
                            editingMode = .startedAt
                        }
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.tight) {
                        HStack(spacing: Theme.Spacing.tight) {
                            Text("Ended at")
                                .fixedSize()
                            if viewModel.endsNextDay {
                                Text("+1 day")
                                    .textStyle(.rowMeta)
                                    .fixedSize()
                            }
                        }
                        Chip(
                            viewModel.formatDate(viewModel.endedAt),
                            isSelected: editingMode == .endedAt
                        ) {
                            editingMode = .endedAt
                        }
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.tight) {
                        Text("Paused (s)")
                        Chip(
                            Duration.seconds(viewModel.pauseDuration).formatted(.time(pattern: .hourMinuteSecond)),
                            isSelected: editingMode == .duration
                        ) {
                            editingMode = .duration
                        }
                    }
                }
                .presentationDetents([.medium])
                
                DurationPicker(
                    duration: seconds,
                    range: pickerRange,
                    wrapsHours: editingMode != .duration
                )
                    .animation(.default, value: editingMode)
            }
            .padding(.horizontal, Theme.Spacing.screenH)
            .padding(.top, Theme.Spacing.sheetTop)
            .padding(.bottom, Theme.Spacing.sheetBottom)
        }
    }

    private var pickerRange: ClosedRange<TimeInterval> {
        switch editingMode {
        case .startedAt:
            return DurationPicker.fullDay
        case .endedAt:
            return viewModel.endSecondsRange
        case .duration:
            return 0...viewModel.maxPauseDuration
        }
    }
}

#Preview("Edit") {
    let now = Date.now

    NavigationStack {
        FeedbackView(
            session: Session(
                startedAt: now.addingTimeInterval(-1600),
                endedAt: now.addingTimeInterval(-1200)
            )
        )
    }
    .environment(AppRouter(timer: TimerService()))
    .environment(SettingService())
}

#Preview("Draft") {
    let now = Date.now

    NavigationStack {
        FeedbackView(
            session: Session(
                startedAt: now.addingTimeInterval(-1600),
                endedAt: now.addingTimeInterval(-1200),
                draft: true
            )
        )
    }
    .modelContainer(Session.previewContainer())
    .environment(AppRouter(timer: TimerService()))
    .environment(SettingService())

}
