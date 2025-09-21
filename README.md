# 🕯️ The Candle Project

A comprehensive smart light control system for Wiz lights with native macOS integration, Python CLI tools, and HomeKit bridge support.

## Features

### 🖥️ Native macOS App
- **Menu Bar Integration**: Quick access with candle icon (🕯️)
- **Elegant Native UI**: SwiftUI interface following macOS design guidelines
- **Room Management**: Organize lights into custom rooms with icons
- **Real-time State**: Actual light status checking via UDP protocol
- **Persistent Storage**: Rooms and light configurations saved locally

### 🐍 Python Tools
- **Quick Toggle Script**: Instant all-lights control
- **Advanced TUI**: Rich terminal interface with network mapping
- **Discovery Engine**: Automatic Wiz light detection

### 🏠 HomeKit Integration
- **Apple Home Bridge**: Control lights through Apple's Home app
- **Siri Support**: Voice control via HomeKit integration
- **Automation Ready**: Works with Apple's automation system

## Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   macOS App     │    │  Python CLI     │    │  HomeKit        │
│   (Swift)       │    │  (Python)       │    │  Bridge         │
├─────────────────┤    ├─────────────────┤    ├─────────────────┤
│ • Menu Bar      │    │ • Quick Toggle  │    │ • Apple Home    │
│ • Native UI     │    │ • Rich TUI      │    │ • Siri Control  │
│ • Room Mgmt     │    │ • Network Map   │    │ • Automation    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 │
                    ┌─────────────────┐
                    │   Wiz Lights    │
                    │  UDP Protocol   │
                    │   (Port 38899)  │
                    └─────────────────┘
```

## Project Structure

```
HomeAutomation/
├── CandleApp/                 # Native Swift macOS App
│   ├── Package.swift          # Swift package configuration
│   └── Sources/CandleApp/
│       ├── App.swift          # Main app with menu bar
│       ├── WizLightManager.swift  # UDP networking
│       ├── DataModels.swift   # Room & light models
│       └── HomeKitBridge.swift    # Apple Home integration
├── CandleCLI/                 # Python CLI Tools
│   ├── candle_cli.py         # Rich TUI interface
│   └── requirements.txt      # Python dependencies
├── toggle_lights.py          # Quick toggle script
├── install_cli.sh           # CLI setup script
├── build_swift_app.sh       # Swift build script
└── install_dependencies.sh  # Dependency installer
```

## Quick Start

### 1. Install Dependencies
```bash
./install_dependencies.sh
```

### 2. Quick Light Toggle
```bash
python3 toggle_lights.py
```

### 3. Launch macOS App
```bash
cd CandleApp && swift run
```

### 4. Advanced TUI
```bash
./install_cli.sh
candle-cli
```

## Technical Details

### Wiz Light Protocol
- **Communication**: UDP on port 38899
- **Discovery**: Network broadcast to 192.168.x.255
- **State Check**: `{"method":"getPilot","params":{}}`
- **Toggle**: `{"method":"setPilot","params":{"state":true/false}}`

### Swift Implementation
- **Framework**: SwiftUI with Network framework
- **Architecture**: MVVM with ObservableObject
- **Persistence**: UserDefaults with Codable models
- **Networking**: Native NWConnection (no Python dependencies)

### Python Implementation
- **Libraries**: pywizlight, textual, rich
- **TUI Framework**: Textual for interactive terminal UI
- **Discovery**: Async UDP scanning across network subnets

## Room Management

Create custom rooms with icons and organize your lights:

```
🏠 Living Room     🛏️ Bedroom        🍽️ Kitchen
├─ Main Light      ├─ Bedside        ├─ Ceiling
├─ Corner Lamp     └─ Reading        ├─ Under Cabinet
└─ TV Backlight                      └─ Island
```

## HomeKit Integration

Bridge your Wiz lights to Apple's ecosystem:
- Voice control: "Hey Siri, turn off the living room lights"
- Home app integration
- Automation triggers
- Scene support

## Development

### Build Swift App
```bash
cd CandleApp
swift build
swift run
```

### Python Development
```bash
cd CandleCLI
pip3 install -r requirements.txt
python3 candle_cli.py
```

### Testing Light Discovery
```bash
# Quick network scan
python3 -c "
from pywizlight import wizlight, discovery
import asyncio
async def discover():
    lights = await discovery.discover_lights(broadcast_space='192.168.1.255')
    print(f'Found {len(lights)} lights')
asyncio.run(discover())
"
```

## Troubleshooting

### No Lights Discovered
1. Ensure lights are on the same network
2. Check firewall settings (allow UDP 38899)
3. Verify network broadcast address
4. Test with Python script first

### Menu Bar Not Showing
1. Check macOS version (requires 13+)
2. Grant accessibility permissions
3. Restart app after permission changes

### HomeKit Setup Issues
1. Ensure Home app is configured
2. Check HomeKit entitlements
3. Reset HomeKit database if needed

## Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open Pull Request

## License

MIT License - see LICENSE file for details

## Acknowledgments

- Wiz Connected for the smart light ecosystem
- Apple for HomeKit and SwiftUI frameworks
- Python community for excellent networking libraries