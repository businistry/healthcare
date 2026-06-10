# MyChart Mock (iOS + Admin Portal)

A native SwiftUI mock of the **MyChart** patient portal app, plus a web-based
**admin portal** for editing the client-facing content the app displays. All
data is fictional — not affiliated with Epic Systems or MyChart; this is a UI
recreation for prototyping/demo purposes only.

```
┌──────────────────┐   PUT /api/content    ┌──────────────────┐   GET /api/content   ┌──────────────┐
│  Admin Portal    │ ────────────────────▶ │  Content Server  │ ◀─────────────────── │   iOS App    │
│  (browser)       │   X-Admin-Key auth    │  (Node, no deps) │                      │  (SwiftUI)   │
└──────────────────┘                       │  server/data.json│                      └──────────────┘
                                           └──────────────────┘
```

## 1. Run the content server + admin portal

Requires Node 18+. No npm install needed — the server has zero dependencies.

```bash
node server/server.js
# Admin portal:  http://localhost:8080/admin
# Content API:   http://localhost:8080/api/content
```

- Sign in to the admin portal with the admin key (default **`evergreen-admin`**;
  override with `ADMIN_KEY=yoursecret node server/server.js`).
- Edit any section — patient info, upcoming/past visits, message threads, test
  results (including components and trend history), medications, billing.
- Click **Publish Changes** to save. Content persists in `server/data.json`
  (seeded with demo data on first run). **Reset Demo Data** restores the seed.

## 2. Run the iOS app

> This branch (`xcode-device-build`) ships the app as a full Xcode project so
> it can run on a **physical iPhone** with live admin-portal data. (The
> original `claude/ecstatic-heisenberg-9648dn` branch has the simpler
> `.swiftpm` package version, which is simulator-friendly only.)

### In the simulator

1. On a Mac with **Xcode 15+**, open `MyChartMock.xcodeproj`.
2. Select an iPhone simulator and press **Run** (⌘R).
3. Tap **Log In** with any (or no) credentials.

The app fetches content from `http://127.0.0.1:8080` at launch and on
pull-to-refresh on the Home tab. If the server isn't running, it falls back to
bundled sample data and shows an "Offline demo data" note on Home.

### On a physical iPhone

1. **Xcode → Settings → Accounts → +** and sign in with your Apple ID
   (a free "Personal Team" is enough).
2. Select the **MyChartMock** target → **Signing & Capabilities** → choose your
   Team. If the bundle ID collides, change `com.businistry.mychart-mock` to
   anything unique.
3. On the iPhone: **Settings → Privacy & Security → Developer Mode → On**
   (the phone restarts).
4. Plug the phone in, select it as the run destination, and press ⌘R. On first
   launch, trust yourself on the phone under **Settings → General →
   VPN & Device Management**.
5. For live admin-portal data on the device, edit `macLANAddress` in
   `MyChartMock/ContentAPI.swift` to your Mac's Wi-Fi IP (System Settings →
   Wi-Fi → Details…) and make sure the phone is on the same network. The
   bundled Info.plist already allows local-network HTTP
   (`NSAllowsLocalNetworking`); iOS will ask for Local Network permission the
   first time — tap Allow.

Free-account note: installs expire after 7 days; just press ⌘R to reinstall.

## App features

| Screen | Features |
|---|---|
| **Login** | MyChart-style branded header, username/password, Face ID button (any credentials log in) |
| **Home** | Personalized greeting, shortcut grid with badges, "Coming Up" appointment card, activity feed derived from live content, pull-to-refresh |
| **Visits** | Upcoming/Past segmented list, appointment detail with eCheck-In, video visit join, directions |
| **Messages** | Inbox with unread indicators, threaded conversation bubbles, compose sheet |
| **Test Results** | Results list with NEW badges, components with reference ranges and abnormal flags, provider comments, trend chart (Swift Charts) |
| **Medications** | Active med list with refill request flow |
| **Billing** | Amount due, recent charges with insurance breakdown, pay now |
| **Menu** | Patient profile, full feature menu, log out |

## Admin portal features

- Key-based sign-in (`X-Admin-Key` header; default key `evergreen-admin`)
- Schema-driven forms for every content section, including nested lists
  (messages within threads, lab components and history points within results)
- Add/delete items, unsaved-changes indicator, publish + reset
- Server validates payload shape before persisting; atomic file writes

## Project structure

```
server/
├── server.js              # Zero-dependency Node server: API + static admin UI
├── public/admin.html      # Admin portal (single file, schema-driven forms)
└── data.json              # Published content (generated; gitignored)

MyChartMock.xcodeproj/     # Xcode project (open this)
MyChartMock/
├── Info.plist             # ATS local-networking exception + local network usage string
├── Assets.xcassets        # App icon placeholder + accent color
├── MyChartMockApp.swift   # App entry point + Session state (content + interactions)
├── ContentAPI.swift       # PortalContent model + API client (edit macLANAddress for device testing)
├── Theme.swift            # Colors, card style, badges, avatars
├── Models.swift           # Decodable domain models + bundled fallback data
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

Per-session interactions (eCheck-In, refill requests, read/unread state) are
in-memory and reset on relaunch. There is no real PHI anywhere in the project.
The admin key is demo-grade access control — don't expose this server to the
public internet as-is.
