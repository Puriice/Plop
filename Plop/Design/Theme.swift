//
//  Theme.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 21/11/2569 BE.
//

//
//  Theme.swift
//  Plop
//
//  Design tokens, synced with the design canvas:
//  https://claude.ai/artifact/BN15WTmhBLET1bYyejPgWE  (Home, Timer, Log, History, Stats, Calendar, Locked)
//
//  Views should never use raw hex values, font sizes or magic numbers —
//  always go through Theme.*.
//

import SwiftUI
import UIKit

enum Theme {

    // MARK: Colors
    // Defined in Assets.xcassets/Colors with light & dark variants (generated ColorResource symbols).
    enum Colors {
        // Neutrals
        static let background = Color(.background)  // screen background
        static let surface = Color(.surface)  // cards, tab bar, inputs, selected segment
        static let surfaceMuted = Color(.surfaceMuted)  // settings button, segmented track
        static let border = Color(.border)  // card borders, row dividers, tab bar top
        static let borderStrong = Color(.borderStrong)  // unselected chips, text field border
        static let textPrimary = Color(.textPrimary)  // main text, text on mint & yellow
        static let textSecondary = Color(.textSecondary)  // labels, meta, inactive tabs, Skip
        static let textOnAccent = Color(.textOnAccent)  // text on mint & yellow fills (dark in both modes)
        static let segmentSelected = Color(.segmentSelected)  // selected segment thumb

        // Brand – mint (always dark text on it, never white)
        static let mint = Color(.brandMint)  // Save button
        static let heroBackground = Color(.heroBackground)  // Home hero card
        static let timerBackground = Color(.timerBackground)  // Timer screen background
        static let mintDeep = Color(.mintDeep)  // links, active tab, selected chip, ring, selected bar, badge text
        static let alwaysDeep = Color(.alwaysMintDeep)
        static let mintPressed = Color(.mintPressed)  // pressed links
        static let mintSoft = Color(.mintSoft)  // selected chip fill, type badge
        static let mintBar = Color(.mintBar)  // unselected chart bars

        // Highlight – yellow crown
        static let highlight = Color(.highlight)  // Start, Done
        static let highlightSoft = Color(.highlightSoft)  // insight card
        static let highlightText = Color(.highlightText)  // insight card text
        static let highlightIcon = Color(.highlightIcon)  // insight card lightbulb

        // Danger – red
        static let dangerSoft = Color(.dangerSoft)  // type badge fill for types 1 & 7
        static let dangerText = Color(.dangerText)  // type badge text for types 1 & 7
        static let destructive = Color(.destructive)  // Delete, Delete all sessions

        // On-mint translucency
        static let onMint = Color(.onMint)  // ✕ button, hint pill
        static let haloInner = Color(.haloInner)  // Start button ring 1 (no longer in the design, see startRing)
        static let haloOuter = Color(.haloOuter)  // Start button ring 2 (no longer in the design, see startRing)
        static let startRing = Color(.startRing)  // single outline ring around Start
        static let ringTrack = Color(.ringTrack)  // timer ring track

        // Calendar
        static let visitsLow = Color(.visitsLow)  // day cell with 1 visit
        static let visitsMid = Color(.visitsMid)  // day cell with 2 visits
        static let visitsHigh = Color(.visitsHigh)  // day cell with 3+ visits
        static let textOnMintDeep = Color(.textOnMintDeep)  // today's date on its mintDeep pill
        static let dayHard = Color(.dayHard)  // Type lens: a type 1–2 visit
        static let dayLoose = Color(.dayLoose)  // Type lens: a type 6–7 visit
        static let dayOkay = Color(.dayOkay)  // Feel lens: hardest visit was Okay
        static let dayTough = Color(.dayTough)  // Feel lens: hardest visit was Tough
        // Type "Normal 3–5" and Feel "Easy" use mintBar

        // Locked (Face ID)
        static let scanPulse = mintDeep.opacity(0.35)  // pulse ring while scanning

        // Misc
        static let segmentShadow = Color(.segmentShadow)
        static let scrim = Color(.scrim)  // behind the session sheet
    }

    // MARK: Typography
    // Nunito if bundled (scales with Dynamic Type), otherwise SF Pro Rounded.
    enum Fonts {
        static let appTitle = make(34, .black, .largeTitle)  // "Plop" on Home (app name, stays heavier)
        static let largeTitle = make(34, .semibold, .largeTitle)  // "History", "This week", "Settings"
        static let timerClock = make(68, .semibold, .largeTitle).monospacedDigit()
        static let durationHero = make(56, .semibold, .largeTitle)
            .monospacedDigit()
        static let durationUnit = make(28, .medium, .title)  // "m" / "s" after durationHero
        static let durationHome = make(28, .semibold, .largeTitle)
        static let statValue = make(28, .semibold, .title)  // stat tiles
        static let statUnit = make(17, .medium, .body)  // "m" / "s" after statValue
        static let startLabel = make(22, .semibold, .title2)  // "Start"
        static let chartValue = make(22, .semibold, .title2).monospacedDigit()  // "11 min"
        static let section = make(19, .medium, .title3)  // "Recent"
        static let subheading = make(17, .medium, .headline)  // Log sections, nav title, calendar day title
        static let button = make(18, .semibold, .headline)  // Save, Done, Unlock
        static let buttonOutline = make(18, .medium, .headline)  // Pause / Resume, Waiting for Face ID
        static let rowDuration = make(17, .semibold, .body).monospacedDigit()
        static let badgeNumber = make(17, .semibold, .body)  // type number in the 40pt badge
        static let link = make(17, .medium, .body)  // Back, Skip, Home
        static let rowTitle = make(16, .medium, .body)  // row time, chip labels, "In session", "Last visit…"
        static let searchField = make(16, .regular, .body)  // History search
        static let eyebrow = make(15, .medium, .subheadline)  // date over large title, "Started 21:58"
        static let groupHeader = make(15, .medium, .subheadline)  // "Today", "Yesterday"
        static let seeAll = make(15, .medium, .subheadline)  // "See all", "See in History", "Clear search"
        static let insightTitle = make(15, .medium, .subheadline)  // also empty-state titles
        static let badgeNumberSmall = make(15, .semibold, .subheadline)  // type number in the 32pt badge
        static let body = make(15, .regular, .subheadline)  // text field, sheet note
        static let hint = make(14, .medium, .footnote)  // hint pill
        static let detail = make(14, .medium, .footnote)  // Log time range & type name, sheet date, "min" unit
        static let heroHint = make(14, .regular, .footnote)  // "Tap to start the clock"
        static let segment = make(14, .medium, .footnote)  // segmented control, History filter chips
        static let insightBody = make(14, .regular, .footnote)
        static let rowMeta = make(13, .regular, .footnote)  // "Easy · type 4", note preview, sub-labels
        static let tileLabel = make(13, .medium, .footnote)  // "Today", "Avg. time"
        static let axisLabel = make(12, .medium, .caption)  // chart days, Hard/Normal/Loose
        static let tabLabel = make(11, .medium, .caption2)

        // History session sheet
        static let sheetTitle = make(26, .semibold, .title).monospacedDigit()  // "21:58 – 22:05"
        static let sheetValue = make(18, .semibold, .headline)  // Duration / Feel values
        static let sheetButton = make(17, .semibold, .headline)  // Edit, Delete

        // Settings
        static let footerTitle = make(14, .medium, .footnote)  // "Plop" footer
        static let settingTitle = make(16, .medium, .body)  // "Gentle nudge", "Monday"
        static let stepperValue = make(15, .semibold, .subheadline)
            .monospacedDigit()  // "10 min"
        static let stepperSymbol = make(22, .medium, .title2)  // − / +
        static let listHeader = make(15, .medium, .subheadline)  // "Timer", "Display"

        // Calendar
        static let monthTitle = make(18, .semibold, .headline)  // "November 2026"
        static let monthSummary = make(13, .medium, .footnote)  // "19 days · 29 visits · avg 6m 45s"
        static let calendarDay = make(15, .medium, .subheadline).monospacedDigit()  // day numbers
        static let calendarToday = make(15, .semibold, .subheadline).monospacedDigit()  // today's day number
        static let legend = make(12, .medium, .caption)  // "Visits 0 1 2 3+"
        static let dayStatValue = make(20, .semibold, .title3)  // selected day's Visits / Total time
        static let durationPill = make(15, .semibold, .subheadline).monospacedDigit()  // "6m 42s"

        // Locked (Face ID)
        static let lockWordmark = make(24, .semibold, .title)  // "Plop" next to the lock tile
        static let lockTitle = make(28, .semibold, .title)  // "Plop is locked"
        static let lockSubtitle = make(16, .regular, .body)  // "Your log stays private…"
        static let passcodeLink = make(16, .medium, .body)  // "Use iPhone passcode"
        static let lockFooter = make(12, .medium, .caption)  // "Face ID lock is on · change it in Settings"

        // Letter spacing
        static let largeTitleTracking: CGFloat = -0.5
        static let clockTracking: CGFloat = -1  // timer clock & duration hero
        static let lockTitleTracking: CGFloat = -0.3  // lock wordmark & title

        private static func make(
            _ size: CGFloat,
            _ weight: Font.Weight,
            _ style: Font.TextStyle
        ) -> Font {
            if let name = nunitoName(for: weight),
                UIFont(name: name, size: size) != nil
            {
                return .custom(name, size: size, relativeTo: style)
            }
            return .system(size: size, weight: weight, design: .rounded)
        }

        private static func nunitoName(for weight: Font.Weight) -> String? {
            switch weight {
            case .black: "Nunito-Black"  // 900
            case .heavy: "Nunito-ExtraBold"  // 800
            case .bold: "Nunito-Bold"  // 700
            case .semibold: "Nunito-SemiBold"  // 600
            case .medium: "Nunito-Medium"  // 500
            case .regular: "Nunito-Regular"  // 400
            default: nil
            }
        }
    }

    // MARK: Spacing
    enum Spacing {
        static let screenH: CGFloat = 24  // screen horizontal padding
        static let screenTop: CGFloat = 18  // content top (below status bar)
        static let homeSection: CGFloat = 24  // between Home sections
        static let logSection: CGFloat = 24  // between Log sections
        static let listSection: CGFloat = 16  // History / Stats sections
        static let tile: CGFloat = 12  // between tiles, between bottom buttons
        static let group: CGFloat = 12  // within a group, between chips
        static let tight: CGFloat = 8  // day header → card, chart bars
        static let typeChipGap: CGFloat = 8  // Bristol 1–7 chips
        static let rowH: CGFloat = 16  // row horizontal padding, filter chip padding
        static let rowV: CGFloat = 16  // row vertical padding
        static let tilePadding: CGFloat = 16

        // Home hero
        static let heroV: CGFloat = 28  // hero card vertical padding
        static let heroH: CGFloat = 24  // hero card horizontal padding
        static let heroStack: CGFloat = 16  // "Last visit" → Start → hint
        static let heroHintTop: CGFloat = 12  // extra space above "Tap to start the clock"

        // History session sheet
        static let sheetTop: CGFloat = 12  // above the grabber
        static let sheetBottom: CGFloat = 32
        static let sheetStack: CGFloat = 16  // between sheet sections

        // Settings
        static let settingsH: CGFloat = 20  // Settings content horizontal padding
        static let settingsBottom: CGFloat = 32  // below the footer
        static let nestedRowLeading: CGFloat = 60  // sub-row aligned with labels ("Nudge after")
        static let dangerButtonTop: CGFloat = 8  // above "Delete all sessions"
        static let segmentInset: CGFloat = 4  // segmented track padding & gap, large title inset
        static let hairline: CGFloat = 2  // stepper padding, back chevron → label, footer lines

        // Calendar
        static let calendarCard: CGFloat = 12  // calendar card padding
        static let calendarGrid: CGFloat = 4  // between day cells & weekday labels
        static let dayDots: CGFloat = 4  // between visit dots, number → dots
        static let todayPillH: CGFloat = 8  // today pill horizontal padding
        static let legend: CGFloat = 4  // legend swatch → label
        static let legendItem: CGFloat = 12  // between legend entries
        static let legendRow: CGFloat = 8  // between wrapped legend lines

        // Locked (Face ID)
        static let lockTop: CGFloat = 96  // content top
        static let lockH: CGFloat = 28  // horizontal padding
        static let lockBottom: CGFloat = 44  // below the footer
        static let lockStack: CGFloat = 28  // Face ID glyph → title
    }

    // MARK: Radius
    enum Radius {
        static let hero: CGFloat = 24  // Home mint card
        static let chartCard: CGFloat = 16
        static let tile: CGFloat = 16  // stat tiles, insight card
        static let card: CGFloat = 16  // session cards, settings groups, Delete all sessions
        static let textField: CGFloat = 12  // note field, History search
        static let pill: CGFloat = 12  // hint pill, duration pill
        static let chip: CGFloat = 12
        static let segmentTrack: CGFloat = 12
        static let badge: CGFloat = 12
        static let badgeSmall: CGFloat = 8  // 32pt type badge in the sheet & Calendar
        static let segment: CGFloat = 8
        static let bar: CGFloat = 10
        static let stepper: CGFloat = 12  // − 10 min + track
        static let stepperButton: CGFloat = 10  // − / + inside the track
        static let iconTile: CGFloat = 8  // settings row icon
        static let sheet: CGFloat = 28  // session sheet top corners

        // Calendar
        static let calendarCard: CGFloat = 16
        static let dayCell: CGFloat = 12
        static let todayPill: CGFloat = 8
        static let legendSwatch: CGFloat = 4

        // Locked (Face ID)
        static let lockGlyph: CGFloat = 32  // Face ID glyph tile
    }

    // MARK: Sizes
    enum Size {
        static let buttonHeight: CGFloat = 60
        static let sheetButtonHeight: CGFloat = 54  // Edit / Delete in the session sheet
        static let chipHeight: CGFloat = 52
        static let filterChipHeight: CGFloat = 40  // History filter chips
        static let typeChip: CGFloat = 44
        static let segmentHeight: CGFloat = 36
        static let iconButton: CGFloat = 44
        static let searchField: CGFloat = 44
        static let badge: CGFloat = 40
        static let badgeSmall: CGFloat = 32
        static let startButton: CGFloat = 188
        static let haloInner: CGFloat = 14  // ring widths around Start (no longer in the design, see startRing)
        static let haloOuter: CGFloat = 28
        static let startRingWidth: CGFloat = 1.5  // outline around Start
        static let startRingOffset: CGFloat = 10  // gap between Start and its outline
        static let timerRing: CGFloat = 280
        static let ringStroke: CGFloat = 16
        static let chartHeight: CGFloat = 150
        static let noteHeight: CGFloat = 76
        static let tabBarHeight: CGFloat = 84
        static let sheetGrabber = CGSize(width: 40, height: 5)

        // Settings
        static let settingsRow: CGFloat = 56  // min row height
        static let settingsLinkRow: CGFloat = 52  // "Week starts on", "Delete all sessions"
        static let iconTile: CGFloat = 32  // settings row icon

        // Calendar
        static let dayCell: CGFloat = 44  // day cell height
        static let daySelectedBorder: CGFloat = 2  // selected day outline
        static let visitDot: CGFloat = 5
        static let legendSwatch: CGFloat = 14
        static let nextMonthDisabledOpacity: CGFloat = 0.35
        static let futureDayOpacity: CGFloat = 0.55

        // Locked (Face ID)
        static let lockGlyph: CGFloat = 132  // Face ID glyph tile
        static let lockGlyphIcon: CGFloat = 48
        static let buttonIcon: CGFloat = 22  // lock tile icon, Face ID icon in the button
        static let spinner: CGFloat = 18
        static let spinnerStroke: CGFloat = 2.5
        static let scanPulse: CGFloat = 26  // how far the pulse ring spreads
        static let lockSubtitleWidth: CGFloat = 290
    }
}

enum PlopTextStyle {
    case appTitle, largeTitle, eyebrow, section, subheading, groupHeader
    case rowTitle, rowMeta, rowDuration, tileLabel, statValue, chartValue
    case timerClock, durationHero, durationHome, hint, link, axisLabel
    case listHeader, settingTitle, settingValue, stepperValue, footerTitle
    case monthTitle, monthSummary, calendarDay, calendarToday, legend, durationPill
    case lockWordmark, lockTitle, lockSubtitle, passcodeLink, lockFooter
    case insightTitle, insightBody

    var font: Font {
        switch self {
        case .appTitle: Theme.Fonts.appTitle
        case .largeTitle: Theme.Fonts.largeTitle
        case .eyebrow: Theme.Fonts.eyebrow
        case .section: Theme.Fonts.section
        case .subheading: Theme.Fonts.subheading
        case .groupHeader: Theme.Fonts.groupHeader
        case .rowTitle: Theme.Fonts.rowTitle
        case .rowMeta: Theme.Fonts.rowMeta
        case .rowDuration: Theme.Fonts.rowDuration
        case .tileLabel: Theme.Fonts.tileLabel
        case .statValue: Theme.Fonts.statValue
        case .chartValue: Theme.Fonts.chartValue
        case .timerClock: Theme.Fonts.timerClock
        case .durationHero: Theme.Fonts.durationHero
        case .durationHome: Theme.Fonts.durationHome
        case .hint: Theme.Fonts.hint
        case .link: Theme.Fonts.link
        case .axisLabel: Theme.Fonts.axisLabel
        case .listHeader: Theme.Fonts.listHeader
        case .settingTitle, .settingValue: Theme.Fonts.settingTitle
        case .stepperValue: Theme.Fonts.stepperValue
        case .footerTitle: Theme.Fonts.footerTitle
        case .monthTitle: Theme.Fonts.monthTitle
        case .monthSummary: Theme.Fonts.monthSummary
        case .calendarDay: Theme.Fonts.calendarDay
        case .calendarToday: Theme.Fonts.calendarToday
        case .legend: Theme.Fonts.legend
        case .durationPill: Theme.Fonts.durationPill
        case .lockWordmark: Theme.Fonts.lockWordmark
        case .lockTitle: Theme.Fonts.lockTitle
        case .lockSubtitle: Theme.Fonts.lockSubtitle
        case .passcodeLink: Theme.Fonts.passcodeLink
        case .lockFooter: Theme.Fonts.lockFooter
        case .insightTitle: Theme.Fonts.insightTitle
        case .insightBody: Theme.Fonts.insightBody
        }
    }

    var color: Color {
        switch self {
        case .eyebrow, .groupHeader, .rowMeta, .tileLabel, .axisLabel,
            .listHeader, .settingValue, .monthSummary, .legend,
            .lockSubtitle, .lockFooter:
            Theme.Colors.textSecondary
        case .chartValue, .link, .passcodeLink:
            Theme.Colors.mintDeep
        case .insightTitle, .insightBody:
            Theme.Colors.highlightText
        case .calendarToday:
            Theme.Colors.textOnMintDeep
        default:
            Theme.Colors.textPrimary
        }
    }

    var tracking: CGFloat {
        switch self {
        case .appTitle, .largeTitle: Theme.Fonts.largeTitleTracking
        case .timerClock, .durationHero: Theme.Fonts.clockTracking
        case .lockWordmark, .lockTitle: Theme.Fonts.lockTitleTracking
        default: 0
        }
    }
}

// MARK: - Text styles  →  Text("Plop").textStyle(.largeTitle)

extension View {
    /// Applies font, color and letter spacing in one call.
    /// Pass `color:` to override the default, e.g. `.textStyle(.rowTitle, color: Theme.Colors.mintDeep)`.
    func textStyle(_ style: PlopTextStyle, color: Color? = nil) -> some View {
        font(style.font)
            .foregroundStyle(color ?? style.color)
            .tracking(style.tracking)
    }
}

struct AppBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            Theme.Colors.background
                .ignoresSafeArea()
            content
                .containerBackground(Theme.Colors.background, for: .navigation)
        }
    }
}

extension View {
    func appBackground() -> some View {
        modifier(AppBackgroundModifier())
    }
}
