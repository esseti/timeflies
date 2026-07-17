#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release

APP="TimeFlies.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
mkdir -p "$APP/Contents/Resources"
cp .build/release/TimeFlies "$APP/Contents/MacOS/TimeFlies"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>TimeFlies</string>
    <key>CFBundleIdentifier</key>
    <string>io.chino.timeflies</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleExecutable</key>
    <string>TimeFlies</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSUIElement</key>
    <true/>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
</dict>
</plist>
EOF

# Ad-hoc sign: an unsigned bundle downloaded from the internet gets a
# com.apple.quarantine xattr and Gatekeeper reports it as "damaged" rather
# than the milder "unidentified developer" warning. A valid signature
# (even ad-hoc, no Developer ID) fixes that.
codesign --force --deep --sign - "$APP"

echo "Built $APP"
