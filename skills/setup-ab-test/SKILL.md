---
description: Configure App Store A/B testing (Product Page Optimization) via ASC API. Use when setting up custom product pages, configuring A/B tests for icons/screenshots/descriptions, or analyzing test results.
---

# Setup A/B Test (Product Page Optimization)

Configure and manage App Store Product Page Optimization tests to A/B test app icons, screenshots, previews, and promotional text.

## Overview

Apple's Product Page Optimization (PPO) allows testing up to 3 **treatments** (variants) against the **original** (control) product page. Tests run for a configurable duration and Apple provides conversion rate data.

**What can be tested:**
- App icon
- Screenshots
- App previews (video)
- Promotional text (without a new build)

**What CANNOT be tested:**
- App name, subtitle, description, keywords
- Price or IAP configuration
- Privacy policy or age rating

## Workflow

### 1. Check eligibility

Prerequisites:
- App must have at least one approved version on the App Store
- App must have the default product page set up with all required metadata
- You must have an Admin or App Manager role

```bash
# Verify app has a live version
fastlane app_versions
```

### 2. List existing product page experiments

```bash
# List all experiments and their status
fastlane list_experiments
```

### 3. Create custom product pages (Treatments)

Each treatment is a **custom product page** with different assets. Create up to 3:

```bash
# Create a treatment product page
fastlane create_product_page name:"Dark Theme Screenshots"
```

After creating, you need to configure the treatment's assets (icon, screenshots, etc.) in App Store Connect's web UI or via the API.

### 4. Create an experiment

```bash
# Create a new A/B test experiment
fastlane create_experiment name:"Holiday Icon Test" traffic:50
```

**Parameters:**
- `name` — Experiment name (internal, not shown to users)
- `traffic` — Percentage of traffic to divert to treatments (10-100%). Remaining goes to control. Split evenly across treatments.

### 5. Add treatments to the experiment

```bash
# Link product pages to the experiment as treatments
fastlane add_treatment experiment_id:<id> product_page_id:<page_id>
```

### 6. Start the experiment

```bash
# Start the A/B test (requires App Review approval)
fastlane start_experiment experiment_id:<id>
```

**Important:**
- Experiments require **App Review approval** (usually within 24 hours)
- Minimum test duration: 7 days
- Recommended test duration: 14-28 days for statistical significance
- Tests auto-end after 90 days

### 7. Monitor results

```bash
# Check experiment status and results
fastlane experiment_results experiment_id:<id>
```

**Metrics provided by Apple:**
- **Impressions**: Product page views per variant
- **Conversion rate**: Percentage of viewers who downloaded
- **Improvement**: Relative change vs. control
- **Confidence**: Statistical significance level

### 8. Apply winner

If a treatment wins with sufficient confidence (>90%):

```bash
# Apply the winning treatment as the new default
fastlane apply_treatment experiment_id:<id> treatment_id:<winning_id>
```

This makes the winning product page the new default for all users.

## ASC API endpoints used

| Endpoint | Purpose |
|---|---|
| `GET /v1/apps/{id}/appStoreVersionExperiments` | List experiments |
| `POST /v1/appStoreVersionExperiments` | Create experiment |
| `PATCH /v1/appStoreVersionExperiments/{id}` | Update experiment (start/stop) |
| `GET /v1/appStoreVersionExperiments/{id}/appStoreVersionExperimentTreatments` | List treatments |
| `POST /v1/appStoreVersionExperimentTreatments` | Add treatment |
| `GET /v1/apps/{id}/appCustomProductPages` | List custom product pages |
| `POST /v1/appCustomProductPages` | Create custom product page |

## Best practices

### Test design
- **Test one variable at a time** — Don't change icon AND screenshots simultaneously
- **Have a clear hypothesis** — "Dark icon will increase conversion by 10% for gaming audiences"
- **Ensure sufficient traffic** — Apps with <1000 daily impressions need longer test durations

### Common tests by impact
1. **App icon** — Highest impact. Even small icon changes can shift conversion 5-20%
2. **First screenshot** — Second highest. The hero image is critical
3. **Screenshot order** — Moderate impact. Lead with the strongest value proposition
4. **Promotional text** — Lower impact but easy to test (no new build needed)

### Pitfalls
- Don't stop tests early — wait for statistical significance
- Don't run tests during seasonal events unless that's what you're testing
- Don't forget: users on older iOS versions won't see treatments (they see the default)
- Test results reset if you submit a new app version during the test

$ARGUMENTS
