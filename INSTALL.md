# 🕯️ Candle Project Installation Guide

Complete setup instructions for the Candle Project smart light control system.

## System Requirements

### macOS App
- **macOS**: 13.0+ (Ventura or later)
- **Xcode**: 14.0+ (for development)
- **Swift**: 5.7+
- **Network**: Same WiFi network as Wiz lights

### Python CLI
- **Python**: 3.8+
- **pip**: Latest version
- **Network**: UDP port 38899 access

## Installation Methods

### Option 1: Automated Installation (Recommended)

```bash
# Clone the repository
git clone https://github.com/yourusername/candle-project.git
cd candle-project

# Run automated installer
./install_dependencies.sh

# Test the installation
python3 toggle_lights.py
```

### Option 2: Manual Installation

#### Step 1: Python Environment Setup

```bash
# Create virtual environment (optional but recommended)
python3 -m venv candle-env
source candle-env/bin/activate  # On Windows: candle-env\Scripts\activate

# Install Python dependencies
pip3 install pywizlight textual rich asyncio

# Or install from requirements
cd CandleCLI
pip3 install -r requirements.txt
```

#### Step 2: Swift Package Manager

```bash
cd CandleApp

# Resolve dependencies
swift package resolve

# Build the project
swift build

# Test run
swift run
```

#### Step 3: CLI Tools Setup

```bash
# Make scripts executable
chmod +x install_cli.sh
chmod +x build_swift_app.sh

# Install CLI globally
./install_cli.sh

# Verify installation
candle-cli --help
```

## Component Installation

### 1. Quick Toggle Script

```bash
# Test light discovery
python3 toggle_lights.py

# Expected output:
# Discovering Wiz lights...
# Found 3 lights
# Toggling all lights...
# ✓ Light at 192.168.1.101 toggled
# ✓ Light at 192.168.1.102 toggled
# ✓ Light at 192.168.1.103 toggled
```

### 2. Advanced TUI Interface

```bash
# Install TUI dependencies
pip3 install textual rich

# Launch TUI
cd CandleCLI
python3 candle_cli.py

# Or use global command
candle-cli
```

### 3. Native macOS App

```bash
cd CandleApp

# Development build
swift build

# Run from source
swift run

# Create release build
swift build -c release

# App location
.build/release/CandleApp
```

### 4. HomeKit Bridge Setup

#### Enable HomeKit Entitlements

Add to `CandleApp/Package.swift` if needed:

```swift
// Entitlements for HomeKit
.target(
    name: "CandleApp",
    dependencies: [],
    resources: [.process("Entitlements.plist")]
)
```

#### Configure Home App

1. Open Apple Home app
2. Add new home if none exists
3. Grant HomeKit permissions when prompted
4. Lights will appear as accessories

## Network Configuration

### Firewall Settings

#### macOS Firewall
```bash
# Allow incoming connections on UDP 38899
sudo pfctl -f /etc/pf.conf

# Or disable firewall temporarily for testing
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate off
```

#### Router Configuration
- Ensure multicast/broadcast is enabled
- UDP port 38899 should be open
- All devices on same subnet (192.168.x.x)

### Network Discovery

#### Test Network Connectivity

```bash
# Check your network subnet
ifconfig | grep "inet "

# Test UDP connectivity to specific light
nc -u 192.168.1.101 38899

# Send test command
echo '{"method":"getPilot","params":{}}' | nc -u 192.168.1.101 38899
```

#### Troubleshoot Discovery Issues

```bash
# Manual network scan
nmap -p 38899 192.168.1.0/24

# Check for Wiz lights specifically
python3 -c "
import asyncio
from pywizlight import discovery

async def scan():
    lights = await discovery.discover_lights()
    for light in lights:
        print(f'Found: {light.ip}')

asyncio.run(scan())
"
```

## Verification & Testing

### 1. Test Python Components

```bash
# Quick functionality test
python3 -c "
import asyncio
from pywizlight import wizlight

async def test():
    light = wizlight('192.168.1.101')  # Replace with your light IP
    await light.turn_on()
    print('Light should be on')
    await asyncio.sleep(2)
    await light.turn_off()
    print('Light should be off')

asyncio.run(test())
"
```

### 2. Test Swift App

```bash
cd CandleApp

# Build and run
swift run

# Expected: Menu bar icon appears with candle symbol 🕯️
# Click icon to see light control menu
```

### 3. Test TUI Interface

```bash
# Launch TUI
candle-cli

# Expected: Rich terminal interface with:
# - Network map
# - Light discovery status
# - Interactive controls
```

## Post-Installation Setup

### 1. Create Your First Room

#### Via macOS App:
1. Click 🕯️ in menu bar
2. Select "Open Candle"
3. Click "Add Room"
4. Choose name and icon
5. Drag lights to room

#### Via Configuration:
```bash
# Edit stored rooms (advanced)
defaults read com.candle.CandleApp
```

### 2. Configure Light Names

```python
# Via Python script
from candle_manager import save_light_name
save_light_name("192.168.1.101", "Living Room Main")
save_light_name("192.168.1.102", "Kitchen Island")
```

### 3. HomeKit Integration

1. Launch Candle App
2. Menu: Candle → HomeKit Bridge → Enable
3. Open Home app on iPhone/Mac
4. Lights appear as accessories
5. Test voice control: "Hey Siri, turn on living room"

## Advanced Configuration

### Custom Network Ranges

Edit `WizLightManager.swift`:

```swift
private func getBroadcastAddresses() -> [String] {
    return [
        "192.168.1.255",    // Default
        "10.0.0.255",       // Alternative network
        "172.16.255.255"    // Enterprise network
    ]
}
```

### Performance Tuning

#### Discovery Timeout
```swift
// In WizLightManager.swift
DispatchQueue.global().asyncAfter(deadline: .now() + 5) {  // Increase from 2 to 5 seconds
```

#### Python Async Limits
```python
# In candle_cli.py
MAX_CONCURRENT_SCANS = 50  # Adjust based on network
DISCOVERY_TIMEOUT = 3.0    # Increase for slow networks
```

## Troubleshooting Common Issues

### Issue: "No lights discovered"

**Solutions:**
1. Check network connectivity
2. Ensure lights are powered on
3. Verify same WiFi network
4. Test with Python script first
5. Check firewall settings

### Issue: "Swift build fails"

**Solutions:**
```bash
# Update Xcode command line tools
xcode-select --install

# Clear Swift package cache
swift package clean
swift package resolve

# Check Swift version
swift --version  # Should be 5.7+
```

### Issue: "Menu bar icon not appearing"

**Solutions:**
1. Check macOS version (13.0+ required)
2. Grant accessibility permissions:
   - System Settings → Privacy & Security → Accessibility
   - Add CandleApp
3. Restart app

### Issue: "HomeKit setup fails"

**Solutions:**
1. Reset HomeKit database:
   ```bash
   rm ~/Library/Application\ Support/com.apple.HomeKit/datastore.sqlite*
   ```
2. Sign out/in of iCloud
3. Ensure Home app is configured

## Getting Help

### Debug Mode

#### Swift App Debug:
```bash
swift run CandleApp --debug
```

#### Python Debug:
```bash
CANDLE_DEBUG=1 python3 candle_cli.py
```

### Log Files

- **macOS App**: `~/Library/Logs/CandleApp/`
- **Python CLI**: `./logs/candle.log`
- **System**: `Console.app` → search "Candle"

### Community Support

- **Issues**: GitHub Issues tab
- **Discussions**: GitHub Discussions
- **Wiki**: Detailed troubleshooting guides

## Uninstallation

### Remove Python Components
```bash
pip3 uninstall pywizlight textual rich
rm -rf candle-env/  # If using virtual environment
```

### Remove Swift App
```bash
rm -rf CandleApp/.build/
# Remove from Applications if installed
```

### Remove Configuration
```bash
defaults delete com.candle.CandleApp
rm -rf ~/Library/Application\ Support/CandleApp/
```

---

**Need help?** Check the [README.md](README.md) for feature details or open an issue on GitHub.