---
description: Check IAP and subscription metadata status on App Store Connect. Use when verifying if IAP products are ready for submission, diagnosing MISSING_METADATA issues, or confirming subscription setup.
---

# Check IAP Metadata Status

Investigate the current state of all In-App Purchase products and subscriptions on App Store Connect for this iOS app.

## What to check

Use the project's Fastlane setup (or ASC API directly) to verify ALL of the following:

### 1. Non-Consumable IAP (e.g. lifetime purchase)
- [ ] Product state (should be `READY_TO_SUBMIT` or `APPROVED`)
- [ ] Localizations exist (at least primary language): `name` + `description`
- [ ] Price schedule is set (base territory + price point)
- [ ] Review screenshot uploaded (state = `COMPLETE`)

### 2. Auto-Renewable Subscriptions
- [ ] Product state (should be `READY_TO_SUBMIT` or `APPROVED`)
- [ ] Localizations exist (at least primary language): `name` + `description`
- [ ] Prices set for all territories
- [ ] Review screenshot uploaded (state = `COMPLETE`)
- [ ] Review note provided

### 3. Subscription Group (CRITICAL - often missed!)
- [ ] **Group localizations exist** (at least primary language): `name` + `customAppName`
- Without group localizations, subscriptions will stay `MISSING_METADATA` even if all other fields are complete

### 4. Version Association
- [ ] IAP products are linked to the current app version via "In-App Purchases and Subscriptions" section
- Without this, Apple will reject with "IAP products have not been submitted for review"

## Required metadata summary for MISSING_METADATA → READY_TO_SUBMIT

| Component | Required Fields |
|---|---|
| Subscription Group Localization | `locale`, `name`, `customAppName` |
| Subscription Localization | `locale`, `name`, `description` (optional but recommended) |
| Subscription | `productId`, `name`, `subscriptionPeriod`, `groupLevel` |
| Subscription Price | At least one price point linked |
| Review Screenshot | Uploaded and state = COMPLETE |
| Non-Consumable Localization | `locale`, `name`, `description` |
| Non-Consumable Price Schedule | `baseTerritory` + `manualPrices` with price point |

## How to check

If the project has Fastlane with ASC API lanes:
```bash
fastlane deep_iap_check    # Detailed subscription group + product check
fastlane iap_metadata       # IAP metadata overview
fastlane check_prices       # Price verification
```

If not, use the ASC API directly via the project's existing tooling.

$ARGUMENTS
