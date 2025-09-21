#!/bin/bash
# Candle App - Install Dependencies

echo "🕯️  Candle App - Installing Dependencies"
echo "======================================"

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

# Install pywizlight
echo "📦 Installing pywizlight..."
pip install pywizlight

if [ $? -eq 0 ]; then
    echo "✅ pywizlight installed successfully"
else
    echo "❌ Failed to install pywizlight"
    exit 1
fi

echo ""
echo "🎉 All dependencies installed!"
echo ""
echo "Usage:"
echo "  Toggle Script: ./toggle_lights.py"
echo "  GUI App: python3 candle_app.py"
echo "  macOS App: open 'Candle App.app'"