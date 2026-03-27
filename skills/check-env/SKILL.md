---
description: Check environment setup for ASC API, Fastlane, and RevenueCat MCP. Use when first setting up a project, troubleshooting connection issues, or verifying credentials are configured correctly.
---

# Environment Check

Verify that all required credentials and connections are properly configured.

## Usage

Run the environment check script from the project root:

```bash
/path/to/rork-asc-support-plugin/scripts/check-env.sh [asc_key_path]
```

- Default `asc_key_path`: `fastlane/asc_key.json`

## What it checks

1. **ASC API Key (p8)** — `asc_key.json` exists, `key_id` / `issuer_id` / `key` are present and valid format
2. **Fastlane** — installed, Fastfile exists, BUNDLE_ID configured, available lanes listed
3. **RevenueCat MCP** — `REVENUECAT_API_V2_SECRET_KEY` env var set, `.mcp.json` configured
4. **Maestro** — Maestro CLI installed (optional, needed for `/evaluate-previews`), `MAESTRO_CLI_AI_KEY` env var set (optional, enables Maestro AI evaluation)
5. **Gitignore Safety** — `asc_key.json`, `Local.xcconfig`, `.env` are gitignored

## Example output

```
=== ASC API Key (asc_key.json) ===
  ✓ File exists: fastlane/asc_key.json
  ✓ key_id: XXXXXXXXXX
  ✓ issuer_id: SET (36 chars)
  ✓ key: Valid EC private key format

=== Fastlane ===
  ✓ fastlane installed: 2.225.0
  ✓ Fastfile exists
  ✓ BUNDLE_ID: app.example.myapp
  ✓ Lanes: verify, iap_status, deep_iap_check, check_prices

=== RevenueCat MCP ===
  ✓ REVENUECAT_API_V2_SECRET_KEY: SET (42 chars, prefix: sk_tes...)
  ✓ .mcp.json exists
  ✓ RevenueCat MCP server configured

=== Maestro (Screenshot Capture) ===
  ✓ maestro installed: 1.39.0
  ✓ MAESTRO_CLI_AI_KEY: SET (prefix: sk-ant-api...)

=== Gitignore Safety ===
  ✓ fastlane/asc_key.json: gitignored
  ✓ Local.xcconfig: gitignored
  - .env: not present

All checks passed.
```

Exit code is 0 if all checks pass, non-zero with the count of issues found.

$ARGUMENTS
