#!/usr/bin/env python3
"""
Candle App - Wiz Light Toggle Script
Quick toggle script for all Wiz lights in your network
"""

import asyncio
import sys
from pywizlight import wizlight, discovery

async def discover_lights():
    """Discover all Wiz lights on the network"""
    print("🔍 Discovering Wiz lights...")
    try:
        bulbs = await discovery.discover_lights(broadcast_space="255.255.255.255")
        if not bulbs:
            print("❌ No Wiz lights found on the network")
            return []

        print(f"✅ Found {len(bulbs)} light(s)")
        for bulb in bulbs:
            print(f"   • {bulb.ip}")
        return bulbs
    except Exception as e:
        print(f"❌ Error discovering lights: {e}")
        return []

async def get_lights_state(lights):
    """Get current state of all lights"""
    states = []
    for light in lights:
        try:
            await light.updateState()
            is_on = light.state.get_state() if light.state else False
            states.append(is_on)
        except Exception as e:
            print(f"⚠️  Error getting state for {light.ip}: {e}")
            states.append(False)
    return states

async def toggle_all_lights():
    """Toggle all Wiz lights on the network"""
    lights = await discover_lights()
    if not lights:
        return

    print("\n📊 Checking current light states...")
    states = await get_lights_state(lights)

    # Determine action: if any light is on, turn all off; otherwise turn all on
    any_on = any(states)
    action = "off" if any_on else "on"

    print(f"\n💡 Turning all lights {action}...")

    tasks = []
    for light in lights:
        try:
            if action == "on":
                tasks.append(light.turn_on())
            else:
                tasks.append(light.turn_off())
        except Exception as e:
            print(f"⚠️  Error creating task for {light.ip}: {e}")

    if tasks:
        try:
            await asyncio.gather(*tasks, return_exceptions=True)
            print(f"✅ All lights turned {action}")
        except Exception as e:
            print(f"❌ Error executing toggle: {e}")

async def main():
    """Main function"""
    print("🕯️  Candle App - Wiz Light Toggle")
    print("=" * 35)

    try:
        await toggle_all_lights()
    except KeyboardInterrupt:
        print("\n🛑 Operation cancelled")
    except Exception as e:
        print(f"❌ Unexpected error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    asyncio.run(main())