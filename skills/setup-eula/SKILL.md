---
description: Create and configure Terms of Use (EULA) for App Store submission. Use when Apple rejects for missing EULA, or when setting up subscription-based app for the first time.
---

# Setup EULA / Terms of Use

Create a Terms of Use document and configure it in the app and App Store Connect.

## Options

### Option 1: Custom EULA (recommended for subscription apps)
Create a custom Terms of Use that explicitly covers:
- Subscription terms (auto-renewal, cancellation, billing)
- Lifetime purchase terms (if applicable)
- User responsibilities
- Intellectual property
- Disclaimer of warranties
- Governing law

Publish as a GitHub Gist or web page, then link from:
1. **App's Paywall/purchase screen** — functional link
2. **App's Settings screen** — functional link
3. **App Store description** — URL in description text
4. **App Store Connect EULA field** (optional alternative to description)

### Option 2: Apple's Standard EULA
Use Apple's built-in EULA and link to it:
```
https://www.apple.com/legal/internet-services/itunes/dev/stditems/
```

Add this URL in the app and app description.

## EULA template structure

A good custom EULA should include (bilingual if app supports multiple languages):

1. **Acceptance of Terms**
2. **Description of Service**
3. **Subscriptions and Purchases**
   - Auto-renewal terms
   - Cancellation policy (24h before period end)
   - Billing to Apple ID
   - How to manage in App Store settings
4. **Intellectual Property**
5. **User Responsibilities**
6. **Disclaimer of Warranties**
7. **Limitation of Liability**
8. **Changes to Terms**
9. **Governing Law**
10. **Contact**

## Publishing as Gist

```bash
gh gist create TERMS_OF_USE.md --public --desc "App Name - Terms of Use"
```

## Code changes needed

In the Paywall/purchase view, add links:
```swift
Link("Privacy Policy", destination: URL(string: "PRIVACY_URL")!)
Link("Terms of Use", destination: URL(string: "EULA_URL")!)
```

In Settings view, add a link in the "About" section.

## ASC metadata update

Add EULA URL to app description (both locales):
```
Privacy Policy: https://...
Terms of Use: https://...
```

$ARGUMENTS
