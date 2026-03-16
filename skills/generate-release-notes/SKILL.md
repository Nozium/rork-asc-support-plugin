---
description: Generate App Store release notes from git history. Use when preparing a new version for submission, writing "What's New" text, or translating release notes to multiple locales.
---

# Generate Release Notes

Generate structured, review-optimized release notes from git history and user input for App Store submission.

## Workflow

### 1. Gather changes

Collect changes since the last release tag or specified commit range:

```bash
# Find last release tag
git tag --sort=-creatordate | head -5

# Get commits since last tag
git log <last_tag>..HEAD --oneline --no-merges

# Or since a specific date
git log --since="2 weeks ago" --oneline --no-merges
```

### 2. Classify changes

Categorize each change into one of three types:

| Type | Label | Use when |
|---|---|---|
| **New** | New | Entirely new feature or capability |
| **Improved** | Improved | Enhancement to existing feature |
| **Fixed** | Fixed | Bug fix |

### 3. Draft release notes

**Rules:**
- **170-character hook rule**: Front-load the most impactful change in the first line — this is what users see before tapping "more"
- **Benefit-focused**: Describe what the user gains, not what the code does
  - Bad: "Refactored networking layer"
  - Good: "Faster loading times across the app"
- **Banned phrases**: Never use "Bug fixes and improvements" — it's lazy and hurts conversion
- **Tone**: Professional but approachable. No jargon, no internal references
- **Format**: Bullet points with type prefix, e.g. "- New: ..." / "- Improved: ..." / "- Fixed: ..."
- **Length**: 3-8 bullet points. Keep total under 4000 characters

**Example output:**
```
Introducing Dark Mode — your eyes will thank you during late-night sessions.

- New: Dark Mode support across all screens
- New: Widget for quick access to recent items
- Improved: Search now returns results 3x faster
- Improved: Smoother animations on older devices
- Fixed: Notifications no longer delayed on iOS 17
- Fixed: Rare crash when opening shared links
```

### 4. Promotional text (optional)

If the user wants, also draft promotional text (170 chars max, can be updated without a new build):
- Highlight the single most compelling new feature or seasonal event
- Include a call-to-action

### 5. Multi-locale translation

If the app supports multiple locales, translate the release notes:

**Translation rules:**
- Use formal language register (vous/Sie/usted, not tu/du/tú)
- Do NOT literally translate — adapt for each locale's audience
- Respect character expansion (German ~30% longer, Japanese can be shorter)
- Preserve formatting (bullet points, line breaks)
- Do NOT translate product names, brand names, or technical terms that are commonly left in English

**Common locales:**
- `en-US` (primary)
- `ja` (Japanese)
- `zh-Hans` (Simplified Chinese)
- `ko` (Korean)
- `de-DE` (German)
- `fr-FR` (French)
- `es-ES` (Spanish)

### 6. Upload via Fastlane

Use the Fastlane lane to set the "What's New" text on ASC:

```bash
# Single locale
fastlane set_whats_new text:"Release notes here" locale:en-US

# Or update via ASC API directly
fastlane set_whats_new text:"リリースノート" locale:ja
```

### 7. Verify

After uploading, confirm the release notes are set:

```bash
fastlane get_whats_new
```

## Anti-patterns to avoid

| Anti-pattern | Why it's bad | Better alternative |
|---|---|---|
| "Bug fixes and improvements" | Generic, hurts conversion | List specific fixes |
| "Updated for iOS 18" | Vague | "New: Live Activities for real-time tracking" |
| "Performance improvements" | Unmeasurable claim | "Improved: App launches 40% faster" |
| "Minor fixes" | Disrespects the user's update | "Fixed: Profile photo now saves correctly" |
| Internal jargon | Users don't care about your architecture | User-facing benefit description |

$ARGUMENTS
