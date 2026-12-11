#!/usr/bin/env bash
# Generates the Android and iOS launcher-icon resources for one event icon.
#
# Usage (from the repo root, macOS with Xcode installed):
#   tool/app_icons/generate_event_icon.sh <source-image> <icon_id> <IosAppIconName> [crop_percent]
#
# Example:
#   tool/app_icons/generate_event_icon.sh tool/app_icons/source/christmas.jpg christmas AppIconChristmas 0
#
# crop_percent (0-20, default 0) trims that share of every edge, centred. Use it only to
# remove baked-in rounded corners or a border; the artwork itself is never redrawn.
# A preview of how the icon looks under Android and iOS masks is written to
# build/app_icon_previews/<icon_id>_preview.png. Look at it before committing.
#
# After generating, register the icon in code: see tool/app_icons/README.md.
set -euo pipefail

if [[ $# -lt 3 || $# -gt 4 ]]; then
  sed -n '2,15p' "$0"
  exit 64
fi

source_image="$1"
icon_id="$2"
ios_name="$3"
crop_percent="${4:-0}"

# Names end up in Android resource names and Xcode asset names, so keep them strict.
if [[ ! "$icon_id" =~ ^[a-z][a-z0-9_]{0,30}$ ]]; then
  echo "icon_id must be lower_snake_case (a-z, 0-9, _), max 31 chars: $icon_id" >&2
  exit 64
fi
if [[ "$icon_id" == "default" ]]; then
  echo "'default' is the primary icon; regenerate it with flutter_launcher_icons instead." >&2
  exit 64
fi
if [[ ! "$ios_name" =~ ^AppIcon[A-Z][A-Za-z0-9]{0,30}$ ]]; then
  echo "IosAppIconName must look like AppIconChristmas: $ios_name" >&2
  exit 64
fi
if [[ ! -f "$source_image" ]]; then
  echo "source image not found: $source_image" >&2
  exit 66
fi

repo_root="$(cd "$(dirname "$0")/../.." && pwd)"

swift "$repo_root/tool/app_icons/IconTool.swift" \
  --input "$source_image" \
  --id "$icon_id" \
  --ios-name "$ios_name" \
  --crop-percent "$crop_percent" \
  --android-res "$repo_root/android/app/src/main/res" \
  --ios-assets "$repo_root/ios/Runner/Assets.xcassets" \
  --preview-dir "$repo_root/build/app_icon_previews"
