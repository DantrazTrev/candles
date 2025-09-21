#!/bin/bash
# Build native Swift Candle App

echo "🕯️  Building Native Swift Candle App"
echo "===================================="

cd CandleApp

# Check if Swift is available
if ! command -v swift &> /dev/null; then
    echo "❌ Swift is not installed. Please install Xcode or Swift toolchain."
    exit 1
fi

echo "✅ Swift found: $(swift --version | head -n1)"

# Build the app
echo "🔨 Building Swift app..."
swift build -c release

if [ $? -eq 0 ]; then
    echo "✅ Swift app built successfully!"

    # Create app bundle
    echo "📦 Creating app bundle..."
    mkdir -p "Candle App.app/Contents/MacOS"
    mkdir -p "Candle App.app/Contents/Resources"

    # Copy executable
    cp .build/release/CandleApp "Candle App.app/Contents/MacOS/CandleApp"

    # Create Info.plist
    cat > "Candle App.app/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>CandleApp</string>
    <key>CFBundleIdentifier</key>
    <string>com.homeautomation.candleapp</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Candle App</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>12.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSUIElement</key>
    <false/>
</dict>
</plist>
EOF

    echo "✅ App bundle created: CandleApp/Candle App.app"
    echo ""
    echo "🎉 Build complete!"
    echo ""
    echo "Usage:"
    echo "  Command line: ./CandleApp/.build/release/CandleApp"
    echo "  GUI App: open 'CandleApp/Candle App.app'"
    echo "  Menu bar app included!"

else
    echo "❌ Build failed"
    exit 1
fi