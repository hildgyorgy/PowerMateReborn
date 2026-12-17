#!/bin/bash
set -euo pipefail

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$project_dir"
swift build
bin_dir="$(swift build --show-bin-path)"
app="$project_dir/build/PowerMateReborn-Dev.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Frameworks" "$app/Contents/Resources"
cp "$bin_dir/PowerMateDriver" "$app/Contents/MacOS/PowerMateDriver"
cp -R "$bin_dir/Sparkle.framework" "$app/Contents/Frameworks/"
cp -R Sources/Resources/. "$app/Contents/Resources/"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>PowerMateDriver</string>
<key>CFBundleIdentifier</key><string>com.hildgyorgy.PowerMateReborn.Dev</string>
<key>CFBundleName</key><string>PowerMateReborn-Dev</string>
<key>CFBundleDisplayName</key><string>PowerMateReborn Dev</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleShortVersionString</key><string>1.2.3-dev</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
<key>NSBluetoothAlwaysUsageDescription</key><string>Connect to a PowerMate Bluetooth controller.</string>
<key>NSAppleEventsUsageDescription</key><string>Control volume on devices without hardware volume control.</string>
</dict></plist>
PLIST
install_name_tool -add_rpath '@executable_path/../Frameworks' "$app/Contents/MacOS/PowerMateDriver"
codesign --force --deep --sign - "$app"
codesign --verify --deep --strict "$app"
printf 'Built %s\n' "$app"
