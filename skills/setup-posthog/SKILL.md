---
description: Set up PostHog analytics for an iOS app. Use when adding usage analytics, screen tracking, or user behavior analysis to a SwiftUI app.
---

# PostHog Setup

Integrate PostHog iOS SDK for product analytics. Captures screen views, app lifecycle events, and custom events while respecting user privacy.

## 1. Add SPM dependency

Add to Xcode project:
- Package URL: `https://github.com/PostHog/posthog-ios.git`
- Version: 3.0.0+ (up to next major)
- Product: `PostHog`

## 2. Create AnalyticsService

Create `Services/AnalyticsService.swift`:

```swift
import Foundation
import PostHog

enum AnalyticsService {
    static func configure() {
        let apiKey = Config.EXPO_PUBLIC_POSTHOG_API_KEY
        let host = Config.EXPO_PUBLIC_POSTHOG_HOST
        guard !apiKey.isEmpty, !host.isEmpty else { return }

        let config = PostHogConfig(apiKey: apiKey, host: host)
        config.captureScreenViews = true
        config.captureApplicationLifecycleEvents = true
        config.sessionReplay = false
        PostHogSDK.shared.setup(config)
    }

    static func capture(_ event: String, properties: [String: Any]? = nil) {
        PostHogSDK.shared.capture(event, properties: properties)
    }
}
```

**Privacy settings:**
- `sessionReplay = false` — no screen recording
- `captureScreenViews = true` — event names only, no visual data
- User input content is never transmitted

## 3. Initialize at app startup

In the `@main` App struct `init()`:

```swift
init() {
    AnalyticsService.configure()
    // ... other initialization
}
```

## 4. Add Config keys

Add to `Config.swift` (or Build Phase script for CI):

```swift
static let EXPO_PUBLIC_POSTHOG_API_KEY = ""
static let EXPO_PUBLIC_POSTHOG_HOST = ""
```

For local development, add to `Local.xcconfig`:
```
POSTHOG_API_KEY = phc_xxxxxxxxxxxxxxxxxxxxx
POSTHOG_HOST = https://us.i.posthog.com
```

## 5. SwiftUI screen tracking (recommended)

Default `captureScreenViews` produces garbled SwiftUI view names. Add explicit screen names:

```swift
EditorView()
    .postHogScreenView("Editor")

PaywallView()
    .postHogScreenView("Paywall")

SettingsView()
    .postHogScreenView("Settings")
```

## 6. Custom events for key actions

```swift
AnalyticsService.capture("thumbnail_exported", properties: [
    "platform": project.platform.rawValue,
    "has_text": !project.overlayText.isEmpty,
    "background_type": project.backgroundType.rawValue
])

AnalyticsService.capture("purchase_completed", properties: [
    "plan": "lifetime"
])
```

## 7. Dashboard setup

After first events arrive at PostHog:

1. Apply the **Mobile Dashboard Template** (one-click)
2. Key out-of-the-box metrics:
   - DAU / MAU
   - App version distribution
   - Device model distribution
   - Retention curves
   - Session frequency
3. Create custom funnels (e.g., App Opened → Editor → Export)
4. Create Paths insight to see screen-to-screen transitions

## Auto-captured events reference

| Event | When |
|---|---|
| `Application Installed` | First launch after install |
| `Application Updated` | First launch after version change |
| `Application Opened` | App opened from terminated state |
| `Application Became Active` | App returns to foreground |
| `Application Backgrounded` | App sent to background |
| `$screen` | Each screen transition |

## Privacy Policy update required

After adding PostHog, update your Privacy Policy to disclose:
- Service name and provider (PostHog, Inc., United States)
- What is collected (screen views, lifecycle events, device info, anonymous ID)
- What is NOT collected (no PII, no user content, no session replay)
- Link to PostHog Privacy Policy: https://posthog.com/privacy

Use `/setup-eula` to update EULA and ASC EULA field accordingly.

$ARGUMENTS
