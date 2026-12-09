# Plop

A small, private iOS app for timing and logging bathroom visits.

<p align="center">
  <img src="docs/home.png" alt="Home" width="130">
  <img src="docs/timer.png" alt="Timer" width="130">
  <img src="docs/checkin.png" alt="Check-in" width="130">
  <img src="docs/calendar.png" alt="Calendar" width="130">
  <img src="docs/stats.png" alt="Stats" width="130">
  <img src="docs/faceid.png" alt="Face ID lock" width="130">
</p>

## Features

- **One-tap timer**: start a session from the home screen, with pause/resume and a Lock Screen timer.
- **Quick check-in**: after each session, record how it went (Easy / Okay / Tough), the Bristol stool type and an optional note. You can also adjust the start, end and paused time.
- **Calendar**: see visits per day at a glance, shaded by how many there were. Filter by day, week, month or all time, and add or edit sessions for any day.
- **Stats**: a weekly chart of time per day, plus visits, average and longest time, your usual time and a routine insight.
- **Gentle nudges**: an optional alarm if a session runs long (1–30 minutes), with snooze.
- **Daily check-in reminder**: an optional notification at a time you pick.
- **Haptics and Face ID lock** settings.

All data stays on your device. Sessions are stored with SwiftData, and notifications are scheduled locally, so nothing is sent anywhere.

## Requirements

- Xcode 26 or later
- iOS 26.5 or later

## Getting started

1. Clone the repo and open `Plop.xcodeproj`.
2. Select the **plop** scheme and an iPhone simulator or device.
3. Build and run (⌘R).

## Project structure

```
Plop/
├── App/          # App entry point, tab view, router
├── Components/   # Reusable views (cards, chips, session cards)
├── Constant/     # Tab names, setting keys, nudge limits
├── Design/       # Theme (colors, spacing, fonts) and button styles
├── Extensions/   # Helpers and preview data
├── Features/     # Home, Timer, Feedback, Calendar, Stats, Setting, Alarm, Notification, FaceID
└── Models/       # Session (SwiftData), Bristol, Feel
```
