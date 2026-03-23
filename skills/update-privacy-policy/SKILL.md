---
description: Update Privacy Policy and EULA when adding or removing third-party services. Use after integrating PostHog, Sentry, RevenueCat, or any other SDK that collects data.
---

# Update Privacy Policy & EULA

Ensures Privacy Policy, Terms of Use, and ASC EULA are consistent and compliant after adding or changing third-party services.

## When to use

- After adding a new SDK (PostHog, Sentry, Firebase, etc.)
- After removing an SDK
- After changing data collection settings (e.g., enabling Session Replay)
- Before App Store submission

## Update checklist

### 1. Identify all third-party services

Scan the project for SDK imports:

```bash
grep -r "import PostHog\|import Sentry\|import RevenueCat\|import Firebase\|import Amplitude" --include="*.swift" -l
```

Cross-reference with SPM dependencies:

```bash
grep "repositoryURL" *.xcodeproj/project.pbxproj
```

### 2. Update PRIVACY_POLICY.md

For each third-party service, document:

```markdown
#### [Service Name] (via [Provider])

The App uses [Provider Full Name] ([Country]) for [purpose].
[Privacy-relevant settings, e.g., "Session Replay is disabled."]
[What is NOT sent, e.g., "User input content is not transmitted."]

[Provider] collects:
- [Data item 1]
- [Data item 2]
- [Data item 3]

**No personally identifiable information is collected. [Additional assurance.]**

[Provider] Privacy Policy: [URL]
```

Update the "Information We Do NOT Collect" section to list all third parties.

Provide both English and Japanese versions.

### 3. Update TERMS_OF_USE.md

Add or update the "Third-Party Services" section:

```markdown
### Third-Party Services

The App uses the following third-party services:
- **[Service]** ([purpose]): [one-line description of data handling]
```

Provide both English and Japanese versions.

### 4. Publish updated documents

Update the hosted versions (GitHub Gist or web page):

```bash
# Update Privacy Policy Gist
gh gist edit <privacy_policy_gist_id> PRIVACY_POLICY.md

# Update Terms of Use Gist
gh gist edit <terms_of_use_gist_id> TERMS_OF_USE.md
```

### 5. Update ASC EULA field

The custom EULA in App Store Connect must also reflect the third-party services:

```bash
# Check current EULA
fastlane check_eula

# Update via ASC API
# PATCH /v1/endUserLicenseAgreements/{id}
# Include a "Third-Party Services" section listing all services
```

### 6. Verify all links work

Test that all URLs in the app are functional:
- Privacy Policy link in PaywallView
- Privacy Policy link in SettingsView
- Terms of Use link in PaywallView
- Terms of Use link in SettingsView

```bash
# Test Gist URLs
curl -s -o /dev/null -w "%{http_code}" https://gist.github.com/YOUR_USER/PRIVACY_GIST_ID
curl -s -o /dev/null -w "%{http_code}" https://gist.github.com/YOUR_USER/TERMS_GIST_ID
```

### 7. Update App Store description

If the description mentions data collection practices, update `metadata.rb` and push to ASC:

```bash
fastlane set_metadata
```

## Third-party service templates

### RevenueCat
```
Purpose: Subscription management
Collects: Purchase history, device technical info, anonymous App User ID
Does NOT collect: PII, user-created content
Privacy: https://www.revenuecat.com/privacy/
```

### PostHog
```
Purpose: Usage analytics
Collects: Screen views, app lifecycle events, device model/OS/app version, anonymous device ID
Does NOT collect: PII, user-created content, session recordings (disabled)
Privacy: https://posthog.com/privacy
```

### Sentry
```
Purpose: Crash monitoring
Collects: Crash reports, stack traces, device model/OS/app version, performance metrics
Does NOT collect: PII, screenshots (disabled), user-created content
Privacy: https://sentry.io/privacy/
```

## Apple review requirements

Apple Guideline 5.1.1 (Data Collection and Storage):
- Clearly describe what data is collected and how it's used
- Provide a functional Privacy Policy link

Apple Guideline 5.1.2 (Data Use and Sharing):
- Disclose all third-party services that receive user data
- Explain the purpose of each service

These disclosures must appear in:
1. App's Privacy Policy (linked from app and ASC)
2. App Store Connect Privacy section (App Privacy questionnaire)
3. EULA / Terms of Use (ASC EULA field)

$ARGUMENTS
