---
description: Evaluate App Store screenshots and previews using Maestro-captured screens and Claude's multimodal analysis. Supports automated capture, persona-based evaluation, and iterative improvement loops.
---

# Evaluate Previews

Capture app screenshots via Maestro, evaluate them with Claude's vision capabilities, and iterate on improvements.

## Prerequisites

- **Maestro CLI** installed (`curl -fsSL "https://get.maestro.mobile.dev" | bash`)
- **iOS Simulator** running with target app installed
- **app-profile.json** (optional) — persona and conversion criteria for evaluation

Run `/check-env` to verify Maestro is available.

## Workflow

### Step 1: Capture screenshots with Maestro

Run a Maestro flow to capture screenshots from the running simulator:

```bash
# Full app walkthrough
APP_BUNDLE_ID=com.yourcompany.yourapp maestro test /path/to/rork-asc-support-plugin/templates/maestro/capture-app-store-screenshots.yaml

# Paywall-specific flow with cropped elements
APP_BUNDLE_ID=com.yourcompany.yourapp maestro test /path/to/rork-asc-support-plugin/templates/maestro/capture-paywall-flow.yaml

# IAP review screenshots
APP_BUNDLE_ID=com.yourcompany.yourapp maestro test /path/to/rork-asc-support-plugin/templates/maestro/capture-iap-review.yaml
```

Or use the Fastlane lane:

```bash
fastlane capture_screenshots flow:capture-app-store-screenshots
```

Screenshots are saved to the `screenshots/` directory relative to the project root.

### Step 2: Read and evaluate screenshots

Claude Code is multimodal — read each captured screenshot and evaluate it:

1. **Read each screenshot file** from the `screenshots/` directory
2. **Evaluate against these criteria:**

   **Visual Quality:**
   - Resolution and clarity (no blur, artifacts, or compression issues)
   - Proper device framing and status bar state
   - No debug overlays, developer tools, or placeholder content

   **App Store Optimization (ASO):**
   - First screenshot communicates core value proposition within 3 seconds
   - Text overlays are readable at thumbnail size
   - Screenshots tell a coherent story in sequence
   - Localized content matches target locale

   **Conversion Criteria:**
   - Paywall screenshot clearly shows pricing and value
   - CTA buttons are prominent and action-oriented
   - Social proof or trust signals are visible where applicable
   - Feature benefits are shown, not just feature names

   **Apple Guidelines Compliance:**
   - Screenshots represent actual app experience
   - No misleading content or features not in the app
   - Appropriate content for all ages (if applicable)
   - IAP review screenshots clearly show purchase UI (Guideline 2.1(b))

### Step 3: Persona-based evaluation (optional)

If `app-profile.json` exists with persona definitions, evaluate each screenshot from each persona's perspective:

```json
{
  "personas": [
    {
      "name": "Power User",
      "goals": ["efficiency", "advanced features"],
      "pain_points": ["complexity", "slow onboarding"]
    },
    {
      "name": "Casual User",
      "goals": ["simplicity", "quick value"],
      "pain_points": ["overwhelming UI", "unclear pricing"]
    }
  ]
}
```

For each persona, score:
- **Relevance** (1-5): Does this screenshot address the persona's goals?
- **Clarity** (1-5): Can the persona understand the value immediately?
- **Motivation** (1-5): Does this screenshot motivate the persona to download/purchase?

### Step 4: Generate evaluation report

Produce a structured report:

```
## Screenshot Evaluation Report

### Summary
- Total screenshots evaluated: N
- Overall score: X/5
- Top issues: [list]

### Per-Screenshot Analysis

#### screenshots/01_home.png
- Visual Quality: 4/5
- ASO Effectiveness: 3/5
- Conversion Potential: 3/5
- Issues: [specific issues]
- Recommendations: [specific improvements]

### Persona Scores
| Screenshot | Power User | Casual User | Average |
|---|---|---|---|
| 01_home | 4.0 | 3.5 | 3.75 |
| 02_paywall | 3.0 | 4.0 | 3.50 |

### Priority Improvements
1. [Highest impact improvement]
2. [Second highest]
3. [Third highest]
```

### Step 5: Iterate — Experience → Evaluate → Improve

After making code changes based on recommendations:

1. **Re-capture**: Run the same Maestro flow to get updated screenshots
2. **Re-evaluate**: Compare new screenshots against previous scores
3. **Track progress**: Note score improvements and remaining issues

```
## Iteration History

### Iteration 1 (baseline)
- Overall: 3.2/5
- Key issues: CTA not prominent, pricing unclear

### Iteration 2
- Overall: 4.1/5 (+0.9)
- Fixed: CTA redesigned, pricing table added
- Remaining: Text readability at thumbnail size
```

Repeat until target scores are met or diminishing returns are reached.

## Maestro AI Integration

Maestro has built-in AI evaluation support for visual defect detection. To use with Anthropic:

```bash
export MAESTRO_CLI_AI_KEY=sk-ant-api-...
export MAESTRO_CLI_AI_MODEL=claude-sonnet-4-6
```

This enables `assertWithAI` and `assertNoDefectsWithAI` commands in Maestro flows for automated visual quality checks.

## Available Maestro Flow Templates

| Template | Purpose |
|---|---|
| `capture-app-store-screenshots.yaml` | Full app walkthrough — home, paywall, settings, profile, feature screens |
| `capture-paywall-flow.yaml` | Detailed paywall capture with cropped CTA, price, features, terms |
| `capture-iap-review.yaml` | IAP review screenshots showing purchase UI for ASC submission |

Customize templates by updating `appId`, tap targets, and accessibility IDs to match your app.

## Tips

- Use `cropOn` with accessibility IDs to capture specific UI elements for detailed evaluation
- Run flows on multiple simulator device sizes for size-specific screenshot sets
- Set `APP_BUNDLE_ID` as an environment variable to avoid editing flow files
- Store evaluation reports in `screenshots/reports/` for iteration tracking
- Combine with `/generate-iap-screenshots` to resize captured screenshots for ASC upload

$ARGUMENTS
