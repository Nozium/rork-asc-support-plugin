---
description: Pre-submission checklist for App Store review. Use before submitting an app version for review to verify all requirements are met, especially for apps with IAP/subscriptions.
---

# App Store Submission Checklist

Validate that all requirements are met before submitting for App Store review.

## App Metadata
- [ ] App name and subtitle set (all locales)
- [ ] Description set (all locales)
- [ ] Keywords set (all locales)
- [ ] Screenshots uploaded for required device sizes
- [ ] Privacy Policy URL set and functional
- [ ] Age rating configured

## For apps with auto-renewable subscriptions (Guideline 3.1.2)

### Required in-app display:
- [ ] Subscription title
- [ ] Subscription duration/period
- [ ] Subscription price
- [ ] **Functional link to Privacy Policy**
- [ ] **Functional link to Terms of Use (EULA)**
- [ ] Subscription management info (how to cancel)

### Required in App Store metadata:
- [ ] Privacy Policy URL in App Store Connect
- [ ] Terms of Use (EULA) — either:
  - Custom EULA in EULA field, OR
  - Link to Terms of Use in app description, OR
  - Link to Apple's standard EULA in app description

### Apple's standard EULA URL:
```
https://www.apple.com/legal/internet-services/itunes/dev/stditems/
```

## IAP Products (Guideline 2.1(b))

### All IAP products must be:
- [ ] State: `READY_TO_SUBMIT` (not `MISSING_METADATA`)
- [ ] **Associated with the app version** via "In-App Purchases and Subscriptions" section
- [ ] Submitted together with the app version binary

### Subscription-specific:
- [ ] Subscription Group has localizations (name + customAppName)
- [ ] Each subscription has localizations (name + description)
- [ ] Prices set for all territories
- [ ] Review screenshot uploaded
- [ ] Review note provided (recommended)

### Non-consumable specific:
- [ ] Localizations set (name + description)
- [ ] Price schedule set (base territory + price point)
- [ ] Review screenshot uploaded

## Common rejection reasons and fixes

| Rejection | Root cause | Fix |
|---|---|---|
| 2.1(b) IAP not submitted | Products not linked to version | Associate IAPs in version's "In-App Purchases and Subscriptions" section |
| 2.1(b) IAP not submitted | Products in MISSING_METADATA | Add missing localizations/prices/screenshots |
| 3.1.2(c) Missing EULA | No Terms of Use link | Add EULA link in app + app description |
| 3.1.2(c) Missing subscription info | Incomplete subscription display | Add price, duration, management info, policy links in Paywall |

$ARGUMENTS
