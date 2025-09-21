#!/bin/bash
# CandleCLI - Installation Script

echo "🕯️ CandleCLI - Installing Terminal User Interface"
echo "==============================================="

# Check if Python 3 is installed
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is not installed. Please install Python 3 first."
    exit 1
fi

echo "✅ Python 3 found: $(python3 --version)"

# Create virtual environment if it doesn't exist
if [ ! -d "venv" ]; then
    echo "🏗️  Creating virtual environment..."
    python3 -m venv venv
fi

# Activate virtual environment
echo "🔄 Activating virtual environment..."
source venv/bin/activate

# Upgrade pip
echo "⬆️  Upgrading pip..."
pip install --upgrade pip

# Install dependencies
echo "📦 Installing dependencies..."
pip install -r requirements.txt

if [ $? -eq 0 ]; then
    echo "✅ All dependencies installed successfully!"
else
    echo "❌ Failed to install dependencies"
    exit 1
fi

# Make the script executable
chmod +x candle_cli.py

echo ""
echo "🎉 CandleCLI installation complete!"
echo ""
echo "Usage:"
echo "  Activate environment: source venv/bin/activate"
echo "  Launch TUI: python candle_cli.py tui"
echo "  CLI commands:"
echo "    python candle_cli.py discover          # Find lights"
echo "    python candle_cli.py toggle            # Toggle all"
echo "    python candle_cli.py map               # Network map"
echo "    python candle_cli.py control <ip>      # Control specific light"
echo ""
echo "  Shortcuts:"
echo "    ./candle_cli.py tui                    # Direct TUI launch"
echo "    ./candle_cli.py discover --format=json # JSON output"