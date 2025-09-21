# 🕯️ The Candle Project

A comprehensive macOS ecosystem for controlling Wiz smart lights with native networking, room management, and HomeKit integration.

## Features

- **Quick Toggle Script**: Instantly toggle all Wiz lights on/off (Python)
- **Native Swift macOS App**: Stunning redesigned UI with glassmorphism effects
- **CandleCLI TUI**: Advanced terminal interface with network mapping
- **Interactive Controls**: Real-time light control with visual feedback
- **Network Topology**: Visualize and map your light network
- **Shortcut Integration**: Native macOS shortcuts support
- **Auto-Discovery**: Automatically finds all Wiz lights on your network
- **30+ Built-in Scenes**: Ocean, Romance, Sunset, Party, and more
- **Menu Bar Integration**: Quick access from system menu bar
- **CLI Tools**: Rich terminal interface with multiple output formats

## Installation

### Option 1: Python Script Only
1. **Install Dependencies**:
   ```bash
   ./install_dependencies.sh
   ```

### Option 2: Native Swift App
1. **Build Swift App**:
   ```bash
   ./build_swift_app.sh
   ```

2. **Create macOS Shortcut** (optional):
   ```bash
   osascript create_shortcut.scpt
   ```

## Usage

### Quick Toggle (Command Line)
```bash
./toggle_lights.py
```

### Native Swift App (Redesigned UI!)
```bash
# Build and run the awesome native app
./build_swift_app.sh
open "CandleApp/Candle App.app"

# Or run directly
./CandleApp/.build/release/CandleApp
```

### CandleCLI - Terminal User Interface
```bash
# Install and launch the TUI
cd CandleCLI
./install_cli.sh
source venv/bin/activate
./candle_cli.py tui

# Or use CLI commands
./candle_cli.py discover
./candle_cli.py toggle
./candle_cli.py map
```

### Python GUI (Alternative)
```bash
python3 candle_app.py
```

### Shortcut Integration
After running the shortcut creator:
1. Open System Preferences → Keyboard → Shortcuts
2. Find "Toggle Wiz Lights" in Services
3. Assign a keyboard shortcut (e.g., ⌘⌥L)

## Features Breakdown

### Toggle Script (`toggle_lights.py`)
- Discovers all Wiz lights automatically
- Smart toggle: turns all lights off if any are on, otherwise turns all on
- Terminal-friendly with emoji status indicators
- Fast execution for shortcuts

### GUI App (`candle_app.py`)
- **Light Discovery**: Auto-finds and lists all Wiz lights
- **Individual Control**: Select any light for detailed control
- **Brightness Control**: 1-255 brightness levels
- **Scene Selection**: 32 built-in Wiz scenes
- **RGB Control**: Full RGB color picker
- **Quick Actions**: Toggle all, turn all off, refresh discovery
- **Status Feedback**: Real-time operation status

### Available Scenes
- **Ambiance**: Ocean, Romance, Sunset, Cozy, Forest
- **Functional**: Daylight, Cool White, Warm White, Focus, Relax
- **Creative**: Party, Club, TV Time, True Colors
- **Seasonal**: Spring, Summer, Fall, Christmas, Halloween
- **Special**: Fireplace, Candlelight, Wake Up, Bedtime

## File Structure

```
HomeAutomation/
├── toggle_lights.py           # Quick toggle script
├── candle_app.py             # GUI application
├── install_dependencies.sh    # Dependency installer
├── create_shortcut.scpt      # Shortcut creator
├── Candle App.app/           # macOS app bundle
│   ├── Contents/
│   │   ├── Info.plist
│   │   └── MacOS/candle_app
└── README.md                 # This file
```

## Keyboard Shortcuts Setup

1. Run the shortcut creator: `osascript create_shortcut.scpt`
2. Open **System Preferences** → **Keyboard** → **Shortcuts**
3. Select **Services** from the sidebar
4. Find "Toggle Wiz Lights" and assign a key combination
5. Recommended: `⌘⌥L` (Command + Option + L)

## Troubleshooting

### No Lights Found
- Ensure Wiz lights are connected to the same WiFi network
- Check that lights are powered on
- Try running discovery multiple times

### Permission Issues
- Run: `chmod +x *.py *.sh`
- For macOS app: `chmod +x "Candle App.app/Contents/MacOS/candle_app"`

### Python Dependencies
- Ensure Python 3.7+ is installed
- Run: `pip3 install pywizlight`

## Advanced Usage

### Command Line Arguments
The toggle script supports silent operation:
```bash
./toggle_lights.py 2>/dev/null
```

### Integration with Other Apps
- **Alfred**: Add as a workflow
- **BetterTouchTool**: Assign to gestures
- **Raycast**: Create a script command
- **Stream Deck**: Use shell script action

## Requirements

- macOS 10.15+ (Catalina or later)
- Python 3.7+
- Wiz smart lights on same network
- `pywizlight` Python library

## License

MIT License - Feel free to modify and distribute!