---
description: Set up missing IAP metadata on App Store Connect. Use when IAP products show MISSING_METADATA and need localizations, group localizations, or review screenshots configured.
---

# Setup IAP Metadata

Fix `MISSING_METADATA` state for IAP products on App Store Connect.

## Diagnosis first

Before making changes, run the check-iap skill or equivalent to identify exactly what's missing. Common missing items:

1. **Subscription Group Localizations** (most commonly missed)
2. **Product Localizations**
3. **Price Schedule** (for non-consumable)
4. **Review Screenshot**

## Fix: Subscription Group Localizations

This is the #1 cause of `MISSING_METADATA` for subscriptions. Use ASC API:

```
POST /v1/subscriptionGroupLocalizations
```

Body:
```json
{
  "data": {
    "type": "subscriptionGroupLocalizations",
    "attributes": {
      "locale": "en-US",
      "name": "<group display name>",
      "customAppName": "<app name>"
    },
    "relationships": {
      "subscriptionGroup": {
        "data": { "type": "subscriptionGroups", "id": "<group_id>" }
      }
    }
  }
}
```

Repeat for each locale (e.g. `ja`, `en-US`).

## Fix: Product Localizations

For subscriptions:
```
POST /v1/subscriptionLocalizations
```

For non-consumable IAP:
```
POST /v2/inAppPurchaseLocalizations
```

Required fields: `locale`, `name`, `description`

## Fix: Non-Consumable Price Schedule

```
POST /v1/inAppPurchasePriceSchedules
```

Include `baseTerritory`, `manualPrices` with a price point ID. Get price point IDs from:
```
GET /v2/inAppPurchases/{id}/pricePoints?filter[territory]=USA&limit=200
```

## After fixing

Re-check with `fastlane deep_iap_check` or equivalent to confirm state changed to `READY_TO_SUBMIT`.

$ARGUMENTS
