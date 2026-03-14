---
description: Check and set IAP pricing on App Store Connect. Use when IAP prices need verification, when prices display incorrectly in the app, or when setting up initial pricing.
---

# Setup IAP Prices

Manage pricing for In-App Purchase products on App Store Connect.

## Price display issues

If the app shows incorrect prices (e.g. $1,480 instead of $9.99):

1. **Check if price schedule exists**: A non-consumable with no price schedule will show garbage values from StoreKit
2. **Verify base territory**: Prices are set per-territory with Apple auto-calculating others
3. **Note**: `localizedPriceString` from StoreKit/RevenueCat formats based on user's App Store region (JPY for Japan, USD for US, etc.) - this is normal behavior

## Check current prices

Use ASC API to verify:

**Non-consumable price schedule:**
```
GET /v1/inAppPurchasePriceSchedules/{iap_id}?include=baseTerritory,manualPrices,automaticPrices
```

**Subscription prices:**
```
GET /v1/subscriptions/{sub_id}/prices?include=subscriptionPricePoint,territory
```

## Set non-consumable price

1. Find the price point ID for desired price:
```
GET /v2/inAppPurchases/{iap_id}/pricePoints?filter[territory]=USA&limit=200
```

2. Create price schedule:
```
POST /v1/inAppPurchasePriceSchedules
```

Body includes `baseTerritory` (e.g. "USA"), `manualPrices` referencing the price point ID. Apple auto-calculates prices for all other territories.

## Common price tiers (USD)

| Price | Typical use |
|---|---|
| $0.99 | Monthly subscription |
| $4.99 | Monthly premium |
| $9.99 | Lifetime / annual |
| $19.99 | Premium lifetime |
| $49.99 | Professional tier |

$ARGUMENTS
