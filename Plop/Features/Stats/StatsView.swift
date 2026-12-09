//
//  StatsView.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 9/12/2569 BE.
//

import SwiftData
import SwiftUI

struct StatsView: View {
    @Query private var sessions: [Session]
    @State private var viewModel: StatsViewModel

    init(today: Date = Calendar.current.startOfDay(for: .now)) {
        let viewModel = StatsViewModel(today: today)
        let start = viewModel.weekInterval.start

        self.viewModel = viewModel
        self._sessions = Query(
            filter: #Predicate {
                !$0.draft
                    && $0.startedAt >= start
            },
            sort: \.startedAt
        )
    }

    var body: some View {
        let sessionsGroup = viewModel.groupByDay(self.sessions)
        let ratios = viewModel.barRatios(sessionsGroup)

        VStack(spacing: Theme.Spacing.listSection) {
            HStack {
                VStack(alignment: .leading, spacing: Theme.Spacing.tight) {
                    Text(viewModel.weekRangeText)
                        .textStyle(.eyebrow)
                    Text("This week")
                        .textStyle(.largeTitle)
                        .fixedSize()
                }
                Spacer()
            }
            VStack {
                HStack(alignment: .bottom) {
                    Text(
                        viewModel.selectingDay.formatted(
                            .dateTime.weekday(.wide)
                        )
                    )
                    .textStyle(.rowTitle)
                    Spacer()

                    Text(
                        Duration.seconds(
                            viewModel.totalDuration(
                                sessionsGroup,
                                on: viewModel.selectingDay
                            )
                        ).formatted(
                            .units(
                                allowed: [.hours, .minutes, .seconds],
                                width: .narrow
                            )
                        )
                    )
                    .textStyle(.chartValue)
                }
                Grid(
                    horizontalSpacing: Theme.Spacing.tight,
                    verticalSpacing: Theme.Spacing.legendRow
                ) {
                    GridRow {
                        ForEach(viewModel.weekdays, id: \.self) { weekday in
                            Button {
                                viewModel.selectingDay = weekday
                            } label: {
                                let filled =
                                    Calendar.current.isDate(
                                        viewModel.selectingDay,
                                        inSameDayAs: weekday
                                    )
                                    ? Theme.Colors.mintDeep
                                    : Theme.Colors.mintBar
                                Color.clear
                                    .overlay(alignment: .bottom) {
                                        RoundedRectangle(
                                            cornerRadius: Theme.Radius.bar
                                        )
                                        .fill(filled)
                                        .frame(
                                            height: Theme.Size.chartHeight
                                                * (ratios[weekday] ?? 0.05)
                                        )
                                    }
                            }
                        }
                    }
                    .frame(height: Theme.Size.chartHeight)

                    GridRow {
                        ForEach(viewModel.weekdays, id: \.self) { weekday in
                            Text(
                                weekday.formatted(
                                    .dateTime.weekday(.abbreviated)
                                )
                            )
                            .textStyle(.legend)
                        }
                    }
                }
            } // Chart
            .frame(maxWidth: .infinity)
            .padding(Theme.Spacing.listSection)
            .background(Theme.Colors.surface)
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .stroke(Theme.Colors.border)
            )

            Grid(
                horizontalSpacing: Theme.Spacing.group,
                verticalSpacing: Theme.Spacing.group
            ) {
                GridRow {
                    Card("Visits", String(sessions.count))
                    Card(
                        "Avg. time",
                        viewModel.averageTime(sessions).formatted(
                            .units(
                                allowed: [.minutes, .seconds],
                                width: .narrow
                            )
                        )
                    )
                }
                GridRow {
                    Card(
                        "Longest",
                        viewModel.longest(sessions).formatted(
                            .units(
                                allowed: [.minutes, .seconds],
                                width: .narrow
                            )
                        )
                    )
                    Card("Usual time", viewModel.usualTime(sessions)?.formatted(date: .omitted, time: .shortened) ?? "-")
                }
            }
            
            if let routine = viewModel.steadyRoutine(sessions) {
                let from = routine.start.formatted(date: .omitted, time: .shortened)
                let to = routine.end.formatted(date: .omitted, time: .shortened)
                
                Grid(
                    alignment: .leading,
                    horizontalSpacing: Theme.Spacing.group,
                    verticalSpacing: Theme.Spacing.hairline
                ) {
                    GridRow {
                        Image(systemName: "lightbulb")
                            .foregroundStyle(Theme.Colors.highlightIcon)
                        Text("Steady routine")
                            .textStyle(.insightTitle)
                    }
                    GridRow {
                        Color.clear.fixedSize()
                        Text("Most of your visits this week landed between \(from) and \(to)")
                            .textStyle(.insightBody)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.Spacing.rowH)
                .padding(.vertical, Theme.Spacing.rowV)
                .background(Theme.Colors.highlightSoft)
                .clipShape(.rect(cornerRadius: Theme.Radius.tile))
            }
            
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.screenH)
        .appBackground()
    }
}

#Preview {
    StatsView()
        .modelContainer(Session.previewContainer())
}
