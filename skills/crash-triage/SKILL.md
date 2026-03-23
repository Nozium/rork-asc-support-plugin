---
description: Fetch and analyze crash reports and beta feedback from App Store Connect. Use for triaging TestFlight crashes, diagnosing production issues, or reviewing beta tester feedback before submission.
---

# Crash Triage

Fetch, analyze, and triage crash reports, performance diagnostics, and beta feedback from App Store Connect.

## Workflow

### 1. Get app and build info

```bash
# List recent builds with processing state
fastlane list_builds

# Or check a specific build
fastlane list_builds version:"1.2.0"
```

### 2. Fetch crash data

Use the Fastlane lanes to pull diagnostic data:

```bash
# Get diagnostic signatures (crash groups) for a specific build
fastlane crash_signatures build_id:<build_id>

# Get detailed logs for a specific signature
fastlane crash_logs signature_id:<signature_id>

# Get beta feedback (text + screenshots from TestFlight testers)
fastlane beta_feedback build_id:<build_id>

# Get performance metrics (hangs, disk writes, launch time)
fastlane perf_metrics build_id:<build_id>
```

### 3. Triage and classify

Organize crash data by severity:

| Severity | Criteria | Action |
|---|---|---|
| **P0 — Critical** | >5% of sessions crash, or data loss | Fix before submission |
| **P1 — High** | 1-5% of sessions, core flow blocked | Fix before submission |
| **P2 — Medium** | <1% of sessions, workaround exists | Plan fix for next release |
| **P3 — Low** | Edge case, rare device/OS combo | Monitor |

### 4. Analyze crash patterns

For each crash signature, identify:

- **Stack trace**: Top frames and the crashing line
- **Device distribution**: Which devices are affected (iPhone/iPad, model)
- **OS distribution**: Which iOS versions
- **Frequency**: Total count and trend (increasing/stable/decreasing)
- **Reproducibility**: Steps to reproduce if possible from beta feedback

### 5. Generate triage report

Present a summary table:

```markdown
## Crash Triage Report — Build 1.2.0 (42)

**Total crashes:** 23
**Unique signatures:** 5
**Affected testers:** 8/15 (53%)

| # | Signature | Count | Severity | Affected OS | Status |
|---|---|---|---|---|---|
| 1 | EXC_BAD_ACCESS in PaymentVC | 12 | P0 | iOS 17.x | Needs fix |
| 2 | NSInternalInconsistencyException in CoreData | 6 | P1 | All | Needs fix |
| 3 | OOM in ImageCache | 3 | P2 | iOS 16.x | Monitor |
| 4 | SIGABRT in WebKit | 1 | P3 | iOS 18.0 beta | Monitor |
| 5 | Hang in MainThread (>2s) | 1 | P2 | All | Plan fix |
```

### 6. Cross-reference with beta feedback

Match crash reports with beta tester feedback:
- Tester-reported issues that correlate with crash signatures
- Screenshots from testers showing the state before crash
- Tester comments about reproduction steps

### 7. Recommendations

Based on the triage:
- **Block submission** if any P0/P1 issues exist
- **Proceed with caution** if only P2/P3 remain
- **Safe to submit** if no crashes or all are P3

### 8. Cross-reference with Sentry (if integrated)

If the app has Sentry SDK integrated, combine ASC crash data with Sentry's richer context:

| Data Source | ASC | Sentry |
|---|---|---|
| Stack traces | Symbolicated (with dSYM) | Symbolicated + source context |
| Breadcrumbs | Not available | Auto-captured (UI, network, lifecycle) |
| Device info | Model, OS | Model, OS, memory, battery, orientation |
| Performance | Hangs, disk writes | App start time, slow/frozen frames, HTTP spans |
| Real-time | 24-48h delay | Near real-time |
| Session health | Not available | Crash-free session/user rate per release |

**Sentry dashboard checks:**
1. **Issues** — New crashes since last build, grouped by signature
2. **Mobile Vitals** — App start time, frame rate regressions
3. **Releases** — Crash-free rate comparison between versions
4. **Alerts** — Any triggered alerts (crash-free < 99%, new issue, etc.)

## Important notes

- ASC diagnostic data has a **24-48 hour delay** — data from the last 2 days may be incomplete
- Crash reports require the build to be distributed via TestFlight or App Store
- Performance diagnostics (hangs, disk writes) are only available for App Store builds
- Beta feedback requires TestFlight testers to explicitly submit feedback

## ASC API endpoints used

| Endpoint | Purpose |
|---|---|
| `GET /v1/builds` | List builds with processing state |
| `GET /v1/builds/{id}/diagnosticSignatures` | Crash/hang signatures for a build |
| `GET /v1/diagnosticSignatures/{id}/logs` | Detailed crash logs for a signature |
| `GET /v1/builds/{id}/betaAppReviewSubmissions` | Review submission status |
| `GET /v1/builds/{id}/betaBuildLocalizations` | "What to Test" text |
| `GET /v1/builds/{id}/buildBetaDetails` | Beta details and feedback |

$ARGUMENTS
