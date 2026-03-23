---
description: Set up Sentry crash reporting for an iOS app. Use when adding crash monitoring, performance tracing, or error tracking to a Swift/SwiftUI app.
---

# Sentry Setup

Integrate Sentry iOS SDK for crash reporting and performance monitoring.

## 1. Add SPM dependency

Add to Xcode project:
- Package URL: `https://github.com/getsentry/sentry-cocoa.git`
- Version: 9.7.0+ (up to next major)
- Product: `Sentry`

## 2. Create CrashReportingService

Create `Services/CrashReportingService.swift`:

```swift
import Foundation
import Sentry

enum CrashReportingService {
    static func configure() {
        let dsn = Config.EXPO_PUBLIC_SENTRY_DSN
        guard !dsn.isEmpty else { return }

        SentrySDK.start { options in
            options.dsn = dsn
            options.enableAutoSessionTracking = true
            options.enableCaptureFailedRequests = true
            options.attachScreenshot = false
            options.enableAutoPerformanceTracing = true
            #if DEBUG
            options.debug = true
            options.environment = "development"
            #else
            options.environment = "production"
            #endif
        }
    }

    static func captureError(_ error: Error) {
        SentrySDK.capture(error: error)
    }

    static func captureMessage(_ message: String) {
        SentrySDK.capture(message: message)
    }
}
```

**Privacy settings:**
- `attachScreenshot = false` — no screenshots captured at crash time
- User input content is never transmitted
- PII is scrubbed from HTTP request headers automatically

## 3. Initialize FIRST at app startup

Sentry must be initialized before any other SDK to capture startup crashes:

```swift
init() {
    CrashReportingService.configure()  // MUST be first
    AnalyticsService.configure()
    configureRevenueCat()
}
```

## 4. Add Config keys

Add to `Config.swift`:

```swift
static let EXPO_PUBLIC_SENTRY_DSN = ""
```

For local development, add to `Local.xcconfig`:
```
SENTRY_DSN = https://xxxxx@oXXXXXX.ingest.us.sentry.io/XXXXXXX
```

## 5. Upload dSYMs (CRITICAL)

Without dSYMs, crash stack traces show memory addresses instead of function names.

### Option A: Fastlane (recommended)

```bash
# Install sentry-cli
brew install getsentry/tools/sentry-cli

# Upload after archive
sentry-cli debug-files upload --org YOUR_ORG --project YOUR_PROJECT \
  path/to/YourApp.app.dSYM
```

### Option B: Xcode Build Phase

Add a Run Script phase:

```bash
if [ "$CONFIGURATION" = "Release" ]; then
    export SENTRY_ORG="your-org"
    export SENTRY_PROJECT="your-project"
    export SENTRY_AUTH_TOKEN="sntrys_xxxxx"
    sentry-cli debug-files upload --include-sources "$DWARF_DSYM_FOLDER_PATH"
fi
```

### Option C: App Store Connect integration

Sentry can pull Bitcode-recompiled dSYMs from ASC automatically. Configure in Sentry project settings.

## 6. Manual error capture

Capture handled errors in catch blocks:

```swift
do {
    try await someOperation()
} catch {
    CrashReportingService.captureError(error)
    // Show user-facing error UI
}
```

## 7. What Sentry auto-captures

### Crash & Error Data
| Data | Description |
|---|---|
| Unhandled crashes | EXC_BAD_ACCESS, SIGABRT, uncaught exceptions |
| Watchdog terminations | OOM kills by iOS |
| HTTP 5xx errors | When `enableCaptureFailedRequests = true` |

### Performance Data
| Metric | Description |
|---|---|
| App Start Time | Cold start and warm start duration |
| Slow Frames | Frames >16.67ms (below 60fps) |
| Frozen Frames | Frames >700ms (visible UI freeze) |
| HTTP Spans | URLSession request duration/status |

### Breadcrumbs (auto-captured trail before crash)
- App lifecycle: `didBecomeActive`, `didEnterBackground`
- UI interactions: touch events on controls
- Navigation: view controller transitions
- Network: URL, method, status code, duration
- System: memory warnings, orientation changes

## 8. Dashboard views

| View | What it shows |
|---|---|
| **Issues** | Grouped crash reports with count, affected users, first/last seen |
| **Performance** | Transaction p50/p75/p95 durations, throughput |
| **Mobile Vitals** | App start times, slow/frozen frame rates by device |
| **Session Health** | Crash-free session %, crash-free user % |
| **Releases** | Per-release adoption, crash-free rate, new issues |

## 9. Recommended alerts

Set up in Sentry > Alerts:

| Alert | Condition | Use case |
|---|---|---|
| New issue | When a new crash type appears | Catch regressions immediately |
| Crash-free rate drop | Crash-free sessions < 99% | Monitor release stability |
| High frequency | Issue seen >50 times in 1 hour | Detect widespread crashes |

## Privacy Policy update required

After adding Sentry, update your Privacy Policy to disclose:
- Service name and provider (Functional Software, Inc. d/b/a Sentry, United States)
- What is collected (crash reports, stack traces, device info, performance metrics)
- What is NOT collected (no PII, no screenshots, no user content)
- Link to Sentry Privacy Policy: https://sentry.io/privacy/

Use `/setup-eula` to update EULA and ASC EULA field accordingly.

$ARGUMENTS
