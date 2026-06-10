# MyChart Mock (iOS)

A native SwiftUI mock of the **MyChart** patient portal app, built with entirely
fictional demo data. Not affiliated with Epic Systems or MyChart — this is a UI
recreation for prototyping/demo purposes only.

## What's included

| Screen | Features |
|---|---|
| **Login** | MyChart-style branded header, username/password, Face ID button (any credentials log in) |
| **Home** | Personalized greeting, shortcut grid with badges, "Coming Up" appointment card, activity feed |
| **Visits** | Upcoming/Past segmented list, appointment detail with eCheck-In, video visit join, directions |
| **Messages** | Inbox with unread indicators, threaded conversation bubbles, compose sheet |
| **Test Results** | Results list with NEW badges, components with reference ranges and abnormal flags, provider comments, trend chart (Swift Charts) |
| **Medications** | Active med list with refill request flow |
| **Billing** | Amount due, recent charges with insurance breakdown, pay now |
| **Menu** | Patient profile, full feature menu, log out |

## Running it

The app ships as a Swift Playgrounds app package (`.swiftpm`) — no `.xcodeproj`
needed:

1. Clone the repo on a Mac with **Xcode 15+** (or an iPad with Swift Playgrounds 4+).
2. Open `MyChartMock.swiftpm` directly in Xcode (File → Open…).
3. Select an iPhone simulator and press **Run**.

Tap **Log In** on the login screen with any (or no) credentials to enter the app.

## Project structure

```
MyChartMock.swiftpm/
├── Package.swift          # iOS app package manifest (iOS 16+)
├── MyChartMockApp.swift   # App entry point + Session state
├── Theme.swift            # Colors, card style, badges, avatars
├── Models.swift           # Domain models + fictional sample data
├── LoginView.swift
├── MainTabView.swift
├── HomeView.swift
├── AppointmentsView.swift
├── MessagesView.swift
├── TestResultsView.swift
├── MedicationsView.swift
├── BillingView.swift
└── MenuView.swift
```

All state is in-memory (`Session` ObservableObject) — eCheck-In, refill
requests, and read/unread message state work within a session and reset on
relaunch. There is no networking and no real PHI anywhere in the app.
