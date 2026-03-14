---
description: Batch generate IAP review screenshots for App Store Connect. Use when setting up IAP products that need review screenshots, or when Apple rejects for missing screenshots.
---

# Generate IAP Review Screenshots

Batch create review screenshots for In-App Purchase products from a source screenshot.

## Usage

Run the screenshot generation script:

```bash
/path/to/rork-asc-support-plugin/scripts/generate-iap-screenshots.sh <source_image> [output_dir] [sizes]
```

### Arguments

| Argument | Default | Description |
|---|---|---|
| `source_image` | (required) | Path to source screenshot (PNG or JPG). Should show your paywall or purchase screen. |
| `output_dir` | `./iap-screenshots` | Output directory for generated screenshots |
| `sizes` | `640x920` | Comma-separated WxH list, or `all` for all device sizes |

### Available sizes

| Size | Device |
|---|---|
| `640x920` | iPhone 4s (3.5-inch) — minimum required |
| `1242x2208` | iPhone 6s Plus (5.5-inch) |
| `1242x2688` | iPhone XS Max (6.5-inch) |
| `1290x2796` | iPhone 15 Pro Max (6.7-inch) |
| `2048x2732` | iPad Pro 12.9-inch |

### Examples

```bash
# Generate minimum required size (640x920)
./scripts/generate-iap-screenshots.sh paywall.png

# Generate for specific devices
./scripts/generate-iap-screenshots.sh paywall.png screenshots "640x920,1290x2796"

# Generate all device sizes
./scripts/generate-iap-screenshots.sh paywall.png screenshots all
```

## Requirements

- macOS (uses `sips` for image processing, built into macOS)
- Source image should be a screenshot of the app's paywall or purchase screen

## After generating

1. Review generated screenshots in the output directory
2. Upload each screenshot to ASC: In-App Purchases > [Product] > Review Screenshot
3. Verify upload status: `fastlane deep_iap_check`

## Tips

- Apple requires at least one review screenshot per IAP product
- The screenshot should clearly show the purchase UI
- 640x920 is the minimum accepted size
- Use a real device screenshot for best results

$ARGUMENTS
