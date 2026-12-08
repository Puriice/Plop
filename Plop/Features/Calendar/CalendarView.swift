//
//  CalendarView.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 26/11/2569 BE.
//

import SwiftData
import SwiftUI

struct CalendarView: View {
    @State private var viewModel = CalendarViewModel()

    var body: some View {
        NavigationStack {
            CalendarContentView(viewModel: viewModel)
                .appBackground()
                .navigationDestination(for: Session.self) { session in
                    FeedbackView(session: session)
                }
        }
    }
}

private struct CalendarContentView: View {
    @Query private var sessions: [Session]
    @Query private var selectedSessions: [Session]
    @Environment(AppRouter.self) private var router

    private var viewModel: CalendarViewModel

    init(viewModel: CalendarViewModel) {
        let monthInterval = viewModel.monthInterval
        let start = monthInterval?.start ?? .distantPast
        let end = monthInterval?.end ?? .distantFuture

        let selectedInterval = viewModel.selectedInterval
        let selectedStart = selectedInterval?.start ?? .distantPast
        let selectedEnd = selectedInterval?.end ?? .distantFuture

        self.viewModel = viewModel
        self._sessions = Query(
            filter: #Predicate {
                !$0.draft
                    && $0.startedAt >= start
                    && $0.startedAt < end
            },
            sort: \.startedAt
        )
        self._selectedSessions = Query(
            filter: #Predicate {
                !$0.draft
                    && $0.startedAt >= selectedStart
                    && $0.startedAt < selectedEnd
            },
            sort: \.startedAt,
            order: .reverse
        )
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        let selectedDate = viewModel.selectedDate
        let groups = viewModel.groupedByDay(selectedSessions)

        VStack(alignment: .leading) {
            Text("Calendar")
                .textStyle(.largeTitle)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.Spacing.screenH)
            VStack(spacing: Theme.Spacing.logSection) {
                VStack(spacing: Theme.Spacing.group) {
                    SegmentedPicker(
                        options: Options.allCases,
                        selection: $viewModel.filteredBy
                    )
                    CalendarPicker(
                        viewModel: viewModel,
                        sessions: sessions,
                        selectedDate: $viewModel.selectedDate
                    )
                }
                .padding(.horizontal, Theme.Spacing.screenH)
                ScrollView {
                    Section {
                        Group {
                            if groups.isEmpty {
                                ContentUnavailableView {
                                    Label(
                                        "No record found",
                                        systemImage: "magnifyingglass"
                                    )
                                } description: {
                                    Text(
                                        "The recorded session will appear here"
                                    )
                                }
                            } else {
                                LazyVStack(spacing: Theme.Spacing.listSection) {
                                    ForEach(groups, id: \.day) { group in
                                        VStack(spacing: Theme.Spacing.tight) {
                                            if viewModel.filteredBy != .Day {
                                                HStack {
                                                    Text(
                                                        viewModel.dayTitle(
                                                            group.day
                                                        )
                                                    )
                                                    .textStyle(.rowTitle)
                                                    Spacer()
                                                    Text(
                                                        "^[\(group.sessions.count) visit](inflect: true)"
                                                    )
                                                    .font(
                                                        Theme.Fonts.insightTitle
                                                    )
                                                    .foregroundStyle(
                                                        Theme.Colors
                                                            .textSecondary
                                                    )
                                                }
                                            }
                                            SessionList(
                                                sessions: group.sessions
                                            )
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.screenH)
                        .id(selectedSessions.first)
                        .transition(.slide)
                    } header: {
                        HStack {
                            Text(viewModel.selectionTitle)
                                .textStyle(.groupHeader)
                            Text(
                                "^[\(selectedSessions.count) visit](inflect: true)"
                            )
                            .font(Theme.Fonts.insightTitle)
                            .foregroundStyle(
                                Theme.Colors.textSecondary
                            )
                            Spacer()
                            Button("Add Session", systemImage: "plus") {
                                let date = selectedDate.settingSecondsOfDay(
                                    Date.now.secondsOfDay
                                )

                                router.openEditForm(
                                    session: Session(
                                        startedAt: date,
                                        endedAt: date.addingTimeInterval(30),
                                        draft: true
                                    )
                                )
                            }
                            .font(Theme.Fonts.seeAll)
                            .foregroundStyle(Theme.Colors.mintDeep)
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, Theme.Spacing.screenH)
                    }
                }
                .animation(.snappy, value: selectedDate)
                .animation(.snappy, value: viewModel.filteredBy)
            }
        }
        .padding(.top, Theme.Spacing.screenTop)
    }

}

private struct SessionList: View {
    @Environment(AppRouter.self) private var router

    let sessions: [Session]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(sessions, id: \.id) {
                session in
                Button {
                    router.openEditForm(session: session)
                } label: {
                    HStack {
                        SessionCard(session: session)
                        Image(
                            systemName: "chevron.right"
                        )
                        .font(
                            .footnote.weight(.semibold)
                        )
                        .foregroundStyle(
                            Theme.Colors.textSecondary
                        )
                    }
                    .padding(.vertical)
                    .padding(.leading)
                }
                .buttonStyle(.plain)
                if session.id
                    != sessions.last?.id
                {
                    Divider()
                        .frame(height: 2)
                        .overlay(
                            Theme.Colors.border
                        )
                }
            }
        }
        .padding(.trailing)
        .background(Theme.Colors.surface)
        .overlay(
            RoundedRectangle(
                cornerRadius: Theme.Radius.card
            )
            .stroke(
                Theme.Colors.border,
                lineWidth: 4
            )
        )
        .clipShape(
            .rect(cornerRadius: Theme.Radius.card)
        )
    }
}

#Preview {
    CalendarView()
        .modelContainer(Session.previewContainer())
        .environment(AppRouter(timer: TimerService()))
}
