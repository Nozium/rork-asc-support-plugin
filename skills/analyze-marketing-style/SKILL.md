---
description: Analyze competitor App Store marketing styles via external deep research, build a structured style guide, and iterate based on ASC Analytics conversion data.
---

# Analyze Marketing Style

Collect competitor App Store metadata through external research tools (Claude.ai Deep Research, web browsing, ASO platforms), structure the findings into an actionable style guide, and iterate based on real App Store performance data.

## Design Philosophy

This skill is a **structured framework**, not a self-contained analysis tool. It guides three phases:
1. **Research** — External deep research to gather competitor data
2. **Synthesis** — Structure findings into an actionable style guide
3. **Iteration** — Measure results via ASC Analytics, refine, repeat

**Non-goals:** Scraping the App Store automatically (against ToS), replacing dedicated ASO tools (App Annie, Sensor Tower, data.ai), or building a self-contained competitor analysis engine.

## Phase 1: External Research

### 1.1 Identify competitors

Ask the user for:
- Their app's **App Store category** (e.g., Productivity, Photo & Video, Utilities)
- Their app's **primary value proposition** (one sentence)
- **3-5 known competitors** (or ask to discover them)

### 1.2 Conduct external research

Guide the user to gather competitor data using one of these approaches:

**Option A: Claude.ai Deep Research** (recommended)
Provide this prompt template for the user to run in Claude.ai with Deep Research enabled:

```
Analyze the top 10 apps in the [{category}] category on the Apple App Store.
For each app, extract and report:
1. Full App Store description text
2. Subtitle text (30 chars shown under app name)
3. Headline structure (benefit-led, feature-led, social-proof-led, or question-led)
4. First 3 screenshot caption texts
5. Keywords visible in title/subtitle
6. Social proof elements (ratings count, awards, press quotes)
7. CTA patterns (free trial language, urgency triggers)
8. Monetization model (free, freemium, subscription, paid)

Focus on apps competing with: [{app_description}]
Return results in structured JSON format.
```

**Option B: Manual web browsing**
Visit `apps.apple.com/app/id{APP_ID}` for each competitor and extract the same data points.

**Option C: ASO platform export**
If the user has access to App Annie, Sensor Tower, or data.ai, export category benchmarks and keyword rankings.

### 1.3 Structured research input format

When the user returns with research results, ask them to paste data in this format (or help them restructure it):

```json
{
  "category": "Productivity",
  "research_date": "2026-03-27",
  "research_source": "Claude.ai Deep Research",
  "competitors_analyzed": [
    {
      "name": "Competitor A",
      "app_id": "123456789",
      "subtitle": "Your daily planner",
      "description_text": "Full description here...",
      "headline_type": "benefit",
      "headline_text": "Plan your day in 30 seconds",
      "screenshot_captions": [
        "Organize tasks effortlessly",
        "Smart reminders that work",
        "Beautiful calendar views"
      ],
      "keywords": ["planner", "tasks", "calendar", "productivity"],
      "social_proof": "4.8★ 50K+ ratings, App of the Day",
      "cta_pattern": "Try free for 7 days",
      "monetization": "freemium_subscription"
    }
  ]
}
```

Accepted even as partial data — fill in `null` for missing fields. The goal is to capture whatever the user was able to gather.

## Phase 2: Synthesis

### 2.1 Pattern analysis

From the structured input, identify patterns across competitors:

| Dimension | Analysis |
|---|---|
| **Headline style** | Most common type (benefit/feature/social-proof/question) |
| **Description structure** | Opening hook → features → social proof → CTA (typical order) |
| **Keyword density** | Most repeated keywords across top apps |
| **Social proof placement** | Where ratings/awards/press appear in the description |
| **CTA patterns** | Free trial language, urgency, scarcity signals |
| **Tone** | Formal vs. casual, technical vs. approachable |
| **Length** | Average description length (characters) |
| **Localization** | Which apps localize vs. English-only |

### 2.2 Generate style guide

Create `docs/marketing-style-guide.md` with this structure:

```markdown
# App Store Marketing Style Guide

## Meta
- **App**: {app_name}
- **Category**: {category}
- **Version**: v1
- **Created**: {date}
- **Based on**: {number} competitor analyses via {research_source}

## Headline Strategy
- **Recommended type**: {benefit|feature|social-proof|question}
- **Pattern**: "{template with placeholders}"
- **Examples from top competitors**: ...
- **Our headline**: ...

## Description Structure
1. **Hook** (first 170 chars — visible before "more"): ...
2. **Key benefits** (3-5 bullets): ...
3. **Feature list**: ...
4. **Social proof**: ...
5. **CTA**: ...

## Keyword Strategy
- **Primary keywords** (must appear in title/subtitle): ...
- **Secondary keywords** (description body): ...
- **Long-tail opportunities**: ...

## Screenshot Captions
- **Caption style**: {benefit-focused|feature-name|how-to}
- **Recommended captions**: ...

## Tone & Voice
- **Register**: {formal|casual|technical|approachable}
- **Perspective**: {first-person|second-person|third-person}
- **Banned phrases**: "Bug fixes and improvements", "Best app ever", ...

## Competitive Gaps
- What competitors are NOT doing that we can exploit: ...

## Version History
| Version | Date | Changes | Conversion Rate |
|---|---|---|---|
| v1 | {date} | Initial style guide | Baseline TBD |
```

### 2.3 Category-specific emphasis

Apply category-specific guidance when synthesizing:

**Utilities**
- Emphasize: efficiency, time-saving, simplicity, reliability
- Avoid: emotional language, lifestyle imagery
- Headline pattern: "{Action} in {time/effort}" — e.g., "Scan documents in 2 seconds"

**Photo & Video**
- Emphasize: creative quality, ease of use, professional results, before/after
- Avoid: technical specs without context
- Headline pattern: "{Professional result} made easy" — e.g., "Studio-quality photos, one tap"

**Productivity**
- Emphasize: workflow improvement, professional use, team collaboration, integrations
- Avoid: consumer-focused casual language
- Headline pattern: "{Outcome} for {audience}" — e.g., "Project management for modern teams"

**Health & Fitness**
- Emphasize: personal goals, science-backed, privacy, progress tracking
- Avoid: medical claims, unrealistic promises
- Headline pattern: "Your {goal} companion" — e.g., "Your personal running coach"

**Games**
- Emphasize: engagement, uniqueness, community, replayability
- Avoid: generic "fun" claims without specifics
- Headline pattern: "{Unique mechanic} meets {familiar genre}" — e.g., "Physics puzzles meet tower defense"

**Finance**
- Emphasize: security, trust, simplicity, real results
- Avoid: guaranteed returns, unsubstantiated claims
- Headline pattern: "{Financial goal} made simple" — e.g., "Investing made simple"

**Education**
- Emphasize: learning outcomes, credibility, engagement, progress
- Avoid: "fun learning" without substance
- Headline pattern: "Learn {skill} {differentiator}" — e.g., "Learn Japanese with native speakers"

## Phase 3: Experience-Based Iteration

### 3.1 Deploy description changes

After generating the style guide, apply it to the app's metadata:

```bash
# Get current description
fastlane get_description locale:en-US

# Set new description based on style guide
fastlane set_description text:"New description here" locale:en-US

# Update promotional text (no new build required)
fastlane set_promotional_text text:"Promotional text here" locale:en-US
```

Record the deployment date and current metrics as the baseline.

### 3.2 Collect baseline metrics

Before deploying changes, capture current performance:

```bash
# Request analytics report for conversion data
fastlane app_analytics metric:conversionRate
```

Record in the style guide's Version History table:
- **Impressions** — Product page views
- **Conversion rate** — Downloads / Impressions
- **Proceeds per paying user** — Revenue efficiency

### 3.3 Wait and measure

After deploying description changes, wait **2-4 weeks** for statistically meaningful data. Remind the user:

> Changes to App Store metadata typically need 2-4 weeks of data to show reliable trends.
> During this period, avoid other changes (icon, screenshots, pricing) that could confound results.

### 3.4 Analyze results

After the waiting period, pull updated metrics:

```bash
# Get updated analytics
fastlane app_analytics metric:conversionRate
```

Compare against baseline:

| Metric | Before (v1 baseline) | After (v1 deployed) | Delta |
|---|---|---|---|
| Impressions | {x} | {y} | {%} |
| Conversion rate | {x}% | {y}% | {+/- pp} |
| Downloads | {x} | {y} | {%} |

### 3.5 Update style guide

Based on results, update `docs/marketing-style-guide.md`:

1. Record metrics in the Version History table
2. Note what worked and what didn't
3. Adjust recommendations based on data:
   - If conversion improved: reinforce the changes, iterate on secondary elements
   - If conversion dropped: revert to previous version, analyze what went wrong
   - If no change: the description may not be the bottleneck — consider testing screenshots or icon via `/setup-ab-test`

Bump the version (v1 → v2) and repeat from Phase 1 or Phase 2.

### 3.6 Iteration loop

```
Phase 1: Research → Phase 2: Style Guide v1 → Deploy
  → Wait 2-4 weeks → Measure
  → Phase 2: Style Guide v2 (updated) → Deploy
  → Wait 2-4 weeks → Measure
  → Repeat until conversion rate plateaus
```

Combine with `/setup-ab-test` for controlled experiments on visual elements (icon, screenshots) while iterating on text elements through this skill.

## ASC API endpoints used

| Endpoint | Purpose |
|---|---|
| `GET /v1/apps/{id}/appStoreVersions/{vid}/appStoreVersionLocalizations` | Get current description |
| `PATCH /v1/appStoreVersionLocalizations/{id}` | Update description text |
| `GET /v1/analyticsReportRequests` | List analytics report requests |
| `POST /v1/analyticsReportRequests` | Request a new analytics report |
| `GET /v1/analyticsReportRequests/{id}/reports` | Get report segments |
| `GET /v1/analyticsReports/{id}/instances` | Get report instances |

## Integration with other skills

| Skill | Integration |
|---|---|
| `/setup-ab-test` | A/B test visual elements identified in competitive analysis |
| `/generate-release-notes` | Apply tone & voice guidelines from the style guide to release notes |
| `/check-submission` | Verify updated metadata passes submission checks |
| `/setup-iap-metadata` | Align IAP descriptions with the overall marketing style |

## Tips

- **Don't optimize in isolation** — Description changes work best alongside screenshot and icon optimization
- **Localize research** — Run separate competitor analyses for each major market (US, Japan, Germany, etc.)
- **Track seasonality** — Conversion rates fluctuate with seasons; compare year-over-year when possible
- **Respect Apple's guidelines** — Avoid superlatives without substantiation ("best", "#1") and competitor mentions

$ARGUMENTS
