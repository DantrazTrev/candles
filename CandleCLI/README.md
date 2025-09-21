# 🕯️ CandleCLI - Terminal User Interface for Wiz Lights

An advanced, feature-rich Terminal User Interface (TUI) for controlling Wiz smart lights with network mapping, real-time visualization, and interactive controls.

## 🚀 Features

### Interactive TUI
- **Real-time Dashboard**: Live updates of all light states
- **Network Topology Map**: Visual representation of your light network
- **Interactive Controls**: Click to control individual lights
- **Tabbed Interface**: Organized sections for different functions
- **Keyboard Shortcuts**: Fast navigation and control

### Command Line Interface
- **Discovery**: Find and map all Wiz lights on your network
- **Bulk Control**: Toggle all lights or turn them off simultaneously
- **Individual Control**: Fine-grained control of specific lights
- **Multiple Output Formats**: Table, JSON, or simple text output
- **Network Mapping**: Visualize your light topology

### Advanced Features
- **Network Mapping**: Automatic subnet detection and organization
- **State Monitoring**: Real-time brightness, RGB, and scene tracking
- **Error Handling**: Graceful handling of network issues
- **Async Operations**: Non-blocking light discovery and control
- **Rich Visualization**: Beautiful terminal graphics and animations

## 📦 Installation

```bash
cd CandleCLI
./install_cli.sh
source venv/bin/activate
```

## 🎮 Usage

### Terminal User Interface (TUI)
```bash
# Launch the full TUI experience
./candle_cli.py tui

# Or with Python
python candle_cli.py tui
```

#### TUI Controls:
- **Tab/Shift+Tab**: Navigate between sections
- **Enter**: Select/activate items
- **q**: Quit application
- **r**: Refresh light states
- **d**: Discover new lights
- **t**: Toggle all lights
- **o**: Turn all lights off
- **m**: Switch to network map view
- **Arrow Keys**: Navigate tables and lists
- **Click**: Mouse support for buttons and selections

### Command Line Interface

#### Discover Lights
```bash
# Table format (default)
./candle_cli.py discover

# JSON format for scripting
./candle_cli.py discover --format=json

# Simple format for parsing
./candle_cli.py discover --format=simple
```

#### Control Individual Lights
```bash
# Turn light on with settings
./candle_cli.py control 192.168.1.100 --on --brightness 200 --rgb "255,128,0"

# Turn light off
./candle_cli.py control 192.168.1.100 --off

# Set scene
./candle_cli.py control 192.168.1.100 --scene 12

# Just change brightness
./candle_cli.py control 192.168.1.100 --brightness 150
```

#### Bulk Operations
```bash
# Toggle all lights (smart toggle - if any are on, turn all off, otherwise turn all on)
./candle_cli.py toggle

# Turn all lights off
./candle_cli.py toggle --off
```

#### Network Mapping
```bash
# Show detailed network topology
./candle_cli.py map
```

## 🖥️ TUI Interface Sections

### 1. 🔥 Lights Tab
- **Live Light Table**: Shows all discovered lights with real-time status
- **Status Indicators**: 🟢 ON / 🔴 OFF visual indicators
- **Sortable Columns**: Click headers to sort by different properties
- **Row Selection**: Click any light row to open detailed controls
- **Auto-refresh**: Continuously updated light states

### 2. 🗺️ Network Map Tab
- **Subnet Visualization**: Groups lights by network subnet
- **Topology Overview**: Shows network structure and light distribution
- **IP Range Display**: Organized by last octet for easy identification
- **Light Density**: See how many lights are on each subnet

### 3. ⚙️ Controls Tab
- **Quick Actions**: Large buttons for common operations
- **Bulk Controls**: Toggle all, turn all off, refresh, discover
- **Status Feedback**: Real-time operation results
- **Progress Indicators**: Visual feedback for long-running operations

## 🎨 Light Control Modal

When you select a light from the table, a detailed control modal opens with:

### Power Control
- **On/Off Switch**: Toggle light power state
- **Visual Feedback**: Immediate status updates

### Brightness Control
- **Slider**: 1-255 brightness range
- **Real-time Preview**: See changes as you slide
- **Apply Button**: Commit changes to the light

### RGB Color Control
- **Individual Sliders**: Separate Red, Green, Blue controls (0-255)
- **Live Color Preview**: See the color as you adjust
- **Precise Control**: Fine-tune each color component

### Scene Selection
- **Scene Picker**: Choose from 30+ built-in Wiz scenes
- **Scene Preview**: See scene descriptions
- **Instant Apply**: Immediate scene changes

## 🌐 Network Features

### Automatic Discovery
- **Broadcast Discovery**: Finds lights across all network segments
- **State Polling**: Retrieves current state for each light
- **Error Recovery**: Handles offline or unresponsive lights gracefully

### Network Mapping
- **Subnet Detection**: Automatically identifies network topology
- **IP Organization**: Groups lights by subnet for better management
- **Visual Topology**: ASCII art representation of your network
- **Light Distribution**: Shows how lights are spread across subnets

## 📊 Output Formats

### Table Format
Beautiful formatted tables with:
- Status indicators (🟢/🔴)
- IP addresses with syntax highlighting
- Brightness levels
- RGB color values
- Scene information
- Last update timestamps

### JSON Format
Structured data perfect for:
- Scripting and automation
- Integration with other tools
- Data processing and analysis
- API consumption

### Simple Format
Clean, parseable output for:
- Shell scripting
- Quick status checks
- Minimal terminal output
- Pipe operations

## 🔧 Advanced Usage

### Automation Scripts
```bash
#!/bin/bash
# Morning routine
./candle_cli.py control 192.168.1.100 --on --scene 9  # Wake up scene
./candle_cli.py control 192.168.1.101 --on --brightness 200

# Evening routine
./candle_cli.py control 192.168.1.100 --on --scene 10 # Bedtime scene
./candle_cli.py control 192.168.1.101 --on --brightness 50
```

### JSON Processing
```bash
# Get all light IPs
./candle_cli.py discover --format=json | jq -r '.[].ip'

# Find lights that are currently on
./candle_cli.py discover --format=json | jq -r '.[] | select(.state.is_on == true) | .ip'

# Get average brightness
./candle_cli.py discover --format=json | jq '[.[].state.brightness] | add/length'
```

### Monitoring Script
```bash
#!/bin/bash
# Monitor lights every 30 seconds
while true; do
    clear
    echo "🕯️ Light Status - $(date)"
    ./candle_cli.py discover
    sleep 30
done
```

## 🎯 Keyboard Shortcuts Reference

| Key | Action | Description |
|-----|--------|-------------|
| `q` | Quit | Exit the application |
| `r` | Refresh | Update all light states |
| `d` | Discover | Find new lights on network |
| `t` | Toggle All | Smart toggle all lights |
| `o` | All Off | Turn all lights off |
| `m` | Map View | Switch to network map |
| `Tab` | Navigate | Move between interface elements |
| `Enter` | Select | Activate selected item |
| `Esc` | Cancel | Close modals or cancel operations |
| `Ctrl+C` | Force Quit | Emergency exit |

## 🛠️ Troubleshooting

### No Lights Found
1. Ensure lights are connected to the same WiFi network
2. Check that lights are powered on
3. Verify network connectivity
4. Try running discovery multiple times

### Connection Errors
- Check firewall settings (UDP port 38899)
- Ensure broadcast packets are allowed
- Verify network subnet configuration

### TUI Display Issues
- Ensure terminal supports Unicode characters
- Check terminal color support
- Verify terminal size (minimum 80x24)

### Performance Issues
- Reduce discovery frequency
- Check network latency to lights
- Ensure sufficient terminal refresh rate

## 🔗 Integration

### Home Assistant
```python
# Example Home Assistant integration
service_data = {
    'entity_id': 'light.wiz_light',
    'brightness': 200,
    'rgb_color': [255, 128, 0]
}
```

### Node-RED
```javascript
// Example Node-RED flow trigger
exec("./candle_cli.py toggle", callback);
```

### Cron Jobs
```bash
# Add to crontab for scheduled control
0 7 * * * /path/to/candle_cli.py control 192.168.1.100 --on --scene 9
0 22 * * * /path/to/candle_cli.py toggle --off
```

## 📚 Dependencies

- **pywizlight**: Wiz light protocol implementation
- **textual**: Modern TUI framework
- **rich**: Terminal formatting and display
- **click**: Command-line interface framework
- **asyncio**: Asynchronous I/O operations

## 🎉 Features Showcase

- **🎨 Beautiful Interface**: Rich colors, animations, and visual feedback
- **⚡ Fast Performance**: Async operations for responsive control
- **🗺️ Network Intelligence**: Automatic topology discovery and mapping
- **🎛️ Fine Control**: Precise RGB, brightness, and scene control
- **📊 Real-time Data**: Live updates and status monitoring
- **🖱️ Mouse Support**: Click to interact with all interface elements
- **⌨️ Keyboard Navigation**: Full keyboard control for power users
- **🔄 Auto-refresh**: Continuous light state monitoring
- **📱 Responsive Design**: Adapts to different terminal sizes
- **🎯 Smart Operations**: Intelligent toggle and bulk control logic