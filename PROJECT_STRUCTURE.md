# 🕯️ The Candle Project - Structure

## Project Overview
The Candle Project is a comprehensive macOS ecosystem for controlling Wiz smart lights.

## Architecture

```
Candle Project/
├── 🖥️ CandleApp/                    # Native Swift macOS Application
│   ├── Sources/CandleApp/
│   │   ├── App.swift                # Main app with menu bar integration
│   │   ├── WizLightManager.swift    # Core networking & light discovery
│   │   ├── DataModels.swift         # Room/Light persistence models
│   │   ├── HomeKitBridge.swift      # Apple HomeKit integration
│   │   └── Package.swift            # Swift package configuration
│   └── .build/                      # Compiled Swift binaries
│
├── 💻 CandleCLI/                     # Terminal User Interface
│   ├── candle_cli.py               # Advanced TUI with network mapping
│   ├── requirements.txt            # Python dependencies
│   ├── install_cli.sh              # TUI setup script
│   └── venv/                       # Python virtual environment
│
├── ⚡ Scripts/                       # Quick automation tools
│   ├── toggle_lights.py            # Fast command-line toggle
│   ├── install_dependencies.sh     # Setup Python environment
│   └── create_shortcut.scpt        # macOS Shortcuts integration
│
└── 📚 Documentation/
    ├── README.md                   # Main project documentation
    ├── PROJECT_STRUCTURE.md       # This file
    └── CONTRIBUTING.md             # Development guidelines
```

## Core Components

### 1. 🖥️ Native macOS App (CandleApp)
- **Pure Swift networking** - No Python dependencies
- **Menu bar integration** - 🕯️ candle icon for quick access
- **Room management** - Organize lights by rooms
- **Persistent storage** - Remember light configurations
- **Real-time state sync** - Always accurate light status
- **HomeKit bridge** - Control through Apple Home app

### 2. 💻 Terminal Interface (CandleCLI)
- **Rich TUI** - Beautiful terminal interface with Textual
- **Network mapping** - Visualize network topology
- **CLI commands** - Scriptable light control
- **Multiple output formats** - JSON, table, simple text

### 3. ⚡ Quick Scripts
- **Instant toggle** - Fast command-line operations
- **Shortcuts integration** - Siri and macOS Shortcuts
- **Automation ready** - Perfect for cron jobs and workflows

## Key Features

### 🏠 Smart Home Integration
- Native HomeKit bridge for Apple Home app control
- Room-based organization (Living Room, Bedroom, etc.)
- Persistent light naming and configuration
- Cross-platform state synchronization

### 🌐 Advanced Networking
- Direct UDP communication with Wiz lights
- Multi-subnet discovery and mapping
- Real-time state verification (not assumptions)
- Offline light detection and recovery

### 🎨 Rich Control Options
- 30+ built-in Wiz scenes
- Full RGB color control
- Individual and bulk operations
- Smart toggle logic (if any on → all off, else all on)

### 🔧 Developer Friendly
- Clean Swift architecture with async/await
- Modular Python TUI with modern libraries
- Comprehensive CLI with multiple output formats
- Easy integration with other tools and scripts

## Data Flow

```
User Input → [macOS App | TUI | Scripts] → WizLightManager → UDP Protocol → Wiz Lights
                     ↓                            ↓
              PersistenceManager ←→ HomeKit Bridge ←→ Apple Home App
                     ↓
              UserDefaults/JSON Storage
```

## Network Protocol

The project uses native UDP communication on port 38899:

```json
// Discovery/State Query
{"method":"getPilot","params":{}}

// Light Control
{"method":"setPilot","params":{"state":true,"dimming":200,"r":255,"g":128,"b":0}}

// Scene Setting
{"method":"setPilot","params":{"state":true,"sceneId":12}}
```

## Platform Requirements

- **macOS 13.0+** (for MenuBarExtra and latest SwiftUI features)
- **Python 3.7+** (for TUI and scripts)
- **Network access** to Wiz lights on same subnet
- **HomeKit permissions** (for Apple Home integration)

## Development Setup

1. **Native App**: `swift build` in CandleApp directory
2. **TUI**: `./install_cli.sh` in CandleCLI directory
3. **Scripts**: `./install_dependencies.sh` in root directory
4. **Git**: Initialized repository ready for version control

## Future Enhancements

- [ ] Advanced scheduling and automation
- [ ] Third-party smart home platform bridges (Google Home, Alexa)
- [ ] Light grouping and scenes management
- [ ] Energy monitoring and usage analytics
- [ ] Remote access through iCloud sync
- [ ] Apple Watch companion app
- [ ] iOS companion app for iPhone/iPad