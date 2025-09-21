#!/usr/bin/env python3
"""
CandleCLI - Terminal User Interface for Wiz Light Control
Advanced TUI with mapping, visualization, and interactive controls
"""

import asyncio
import json
import os
import sys
from typing import List, Dict, Optional
from datetime import datetime

import click
from rich.console import Console
from rich.table import Table
from rich.panel import Panel
from rich.progress import Progress, SpinnerColumn, TextColumn
from rich.layout import Layout
from rich.live import Live
from rich.text import Text
from rich.align import Align
from textual.app import App, ComposeResult
from textual.containers import Container, Horizontal, Vertical
from textual.widgets import (
    Header, Footer, Static, Button, Label, ProgressBar,
    Input, SelectionList, TabbedContent, TabPane, DataTable,
    Switch, RadioSet, RadioButton
)
from textual.reactive import reactive
from textual.screen import ModalScreen
from textual.binding import Binding

from pywizlight import wizlight, discovery, PilotBuilder

console = Console()

class WizLightManager:
    def __init__(self):
        self.lights: List[wizlight] = []
        self.light_states: Dict[str, dict] = {}
        self.network_map: Dict[str, dict] = {}

    async def discover_lights(self) -> List[wizlight]:
        """Discover all Wiz lights on the network"""
        try:
            bulbs = await discovery.discover_lights(broadcast_space="255.255.255.255")
            self.lights = bulbs
            await self.update_all_states()
            await self.generate_network_map()
            return bulbs
        except Exception as e:
            console.print(f"❌ Discovery failed: {e}", style="red")
            return []

    async def update_all_states(self):
        """Update states for all discovered lights"""
        for light in self.lights:
            try:
                await light.updateState()
                state_info = {
                    'ip': light.ip,
                    'is_on': light.state.get_state() if light.state else False,
                    'brightness': light.state.get_brightness() if light.state else 0,
                    'rgb': light.state.get_rgb() if light.state else (0, 0, 0),
                    'scene': light.state.get_scene() if light.state else None,
                    'last_updated': datetime.now().strftime("%H:%M:%S")
                }
                self.light_states[light.ip] = state_info
            except Exception as e:
                self.light_states[light.ip] = {
                    'ip': light.ip,
                    'is_on': False,
                    'brightness': 0,
                    'rgb': (0, 0, 0),
                    'scene': None,
                    'last_updated': 'Error',
                    'error': str(e)
                }

    async def generate_network_map(self):
        """Generate a network topology map of lights"""
        import ipaddress

        for light in self.lights:
            try:
                ip_obj = ipaddress.IPv4Address(light.ip)
                network = str(ipaddress.IPv4Network(f"{light.ip}/24", strict=False).network_address)

                if network not in self.network_map:
                    self.network_map[network] = {
                        'subnet': network,
                        'lights': [],
                        'count': 0
                    }

                self.network_map[network]['lights'].append({
                    'ip': light.ip,
                    'last_octet': int(light.ip.split('.')[-1]),
                    'state': self.light_states.get(light.ip, {})
                })
                self.network_map[network]['count'] += 1

                # Sort lights by last octet for better visualization
                self.network_map[network]['lights'].sort(key=lambda x: x['last_octet'])

            except Exception as e:
                console.print(f"⚠️  Error mapping {light.ip}: {e}", style="yellow")

    def get_light_by_ip(self, ip: str) -> Optional[wizlight]:
        """Get a light object by IP address"""
        for light in self.lights:
            if light.ip == ip:
                return light
        return None

# TUI Application
class LightControlScreen(ModalScreen):
    """Modal screen for controlling individual lights"""

    def __init__(self, light_ip: str, manager: WizLightManager):
        super().__init__()
        self.light_ip = light_ip
        self.manager = manager
        self.light = manager.get_light_by_ip(light_ip)

    def compose(self) -> ComposeResult:
        state = self.manager.light_states.get(self.light_ip, {})

        with Container(id="control-container"):
            yield Static(f"🕯️ Controlling Light: {self.light_ip}", id="control-header")

            with Horizontal():
                with Vertical():
                    yield Label("Power Control")
                    yield Switch(value=state.get('is_on', False), id="power-switch")

                    yield Label("Brightness")
                    yield Input(
                        value=str(state.get('brightness', 255)),
                        placeholder="1-255",
                        id="brightness-input"
                    )

                with Vertical():
                    yield Label("RGB Colors")
                    rgb = state.get('rgb', (255, 255, 255))
                    yield Input(value=str(rgb[0]), placeholder="Red (0-255)", id="red-input")
                    yield Input(value=str(rgb[1]), placeholder="Green (0-255)", id="green-input")
                    yield Input(value=str(rgb[2]), placeholder="Blue (0-255)", id="blue-input")

            with Horizontal():
                yield Button("Apply Changes", variant="primary", id="apply-btn")
                yield Button("Close", variant="default", id="close-btn")

    def on_button_pressed(self, event: Button.Pressed) -> None:
        if event.button.id == "close-btn":
            self.dismiss()
        elif event.button.id == "apply-btn":
            asyncio.create_task(self.apply_changes())

    async def apply_changes(self):
        if not self.light:
            return

        try:
            power_switch = self.query_one("#power-switch", Switch)
            brightness_input = self.query_one("#brightness-input", Input)
            red_input = self.query_one("#red-input", Input)
            green_input = self.query_one("#green-input", Input)
            blue_input = self.query_one("#blue-input", Input)

            if power_switch.value:
                # Apply RGB and brightness
                pilot = PilotBuilder(
                    rgb=(int(red_input.value or 255), int(green_input.value or 255), int(blue_input.value or 255)),
                    brightness=int(brightness_input.value or 255)
                )
                await self.light.turn_on(pilot)
            else:
                await self.light.turn_off()

            # Update states
            await self.manager.update_all_states()
            self.dismiss()

        except Exception as e:
            console.print(f"❌ Error applying changes: {e}", style="red")

class CandleCLIApp(App):
    """Main TUI Application"""

    CSS = """
    Screen {
        background: black;
    }

    #header {
        background: linear-gradient(90deg, orange, red);
        color: white;
        text-align: center;
        height: 3;
    }

    #main-container {
        height: 1fr;
    }

    #lights-table {
        height: 1fr;
        border: solid white;
    }

    #network-map {
        height: 1fr;
        border: solid cyan;
    }

    #status-bar {
        height: 3;
        background: dark_blue;
    }

    .light-on {
        background: green;
        color: white;
    }

    .light-off {
        background: red;
        color: white;
    }

    .network-section {
        border: solid yellow;
        margin: 1;
        padding: 1;
    }
    """

    BINDINGS = [
        Binding("q", "quit", "Quit"),
        Binding("r", "refresh", "Refresh"),
        Binding("d", "discover", "Discover"),
        Binding("t", "toggle_all", "Toggle All"),
        Binding("o", "all_off", "All Off"),
        Binding("m", "show_map", "Network Map"),
        Binding("ctrl+c", "quit", "Quit", show=False),
    ]

    def __init__(self):
        super().__init__()
        self.manager = WizLightManager()
        self.selected_light_ip = None

    def compose(self) -> ComposeResult:
        yield Header(show_clock=True)

        with Container(id="main-container"):
            with TabbedContent(initial="lights"):
                with TabPane("🔥 Lights", id="lights"):
                    yield DataTable(id="lights-table")

                with TabPane("🗺️ Network Map", id="map"):
                    yield Static("", id="network-map")

                with TabPane("⚙️ Controls", id="controls"):
                    with Vertical():
                        yield Button("🔄 Toggle All Lights", id="toggle-all-btn")
                        yield Button("⚫ Turn All Off", id="all-off-btn")
                        yield Button("🔍 Discover Lights", id="discover-btn")
                        yield Button("📊 Refresh States", id="refresh-btn")

        with Container(id="status-bar"):
            yield Static("Welcome to CandleCLI! Press 'd' to discover lights.", id="status-text")

        yield Footer()

    def on_mount(self) -> None:
        """Initialize the app"""
        table = self.query_one("#lights-table", DataTable)
        table.add_columns("Status", "IP Address", "Brightness", "RGB", "Scene", "Last Updated")
        table.cursor_type = "row"

        # Discover lights on startup
        asyncio.create_task(self.discover_lights())

    async def discover_lights(self):
        """Discover lights and update UI"""
        self.update_status("🔍 Discovering lights...")
        lights = await self.manager.discover_lights()

        if lights:
            self.update_status(f"✅ Found {len(lights)} lights")
            self.update_lights_table()
            self.update_network_map()
        else:
            self.update_status("❌ No lights found")

    def update_lights_table(self):
        """Update the lights table with current data"""
        table = self.query_one("#lights-table", DataTable)
        table.clear()

        for ip, state in self.manager.light_states.items():
            status_icon = "🟢 ON" if state.get('is_on', False) else "🔴 OFF"
            rgb = state.get('rgb', (0, 0, 0))
            rgb_str = f"({rgb[0]}, {rgb[1]}, {rgb[2]})"
            scene = state.get('scene', 'None')

            table.add_row(
                status_icon,
                ip,
                str(state.get('brightness', 0)),
                rgb_str,
                str(scene),
                state.get('last_updated', 'Never')
            )

    def update_network_map(self):
        """Update the network map visualization"""
        map_widget = self.query_one("#network-map", Static)

        if not self.manager.network_map:
            map_widget.update("No network data available")
            return

        map_text = "🗺️ Network Topology\n\n"

        for network, data in self.manager.network_map.items():
            map_text += f"📍 Subnet: {network}/24 ({data['count']} lights)\n"
            map_text += "   " + "─" * 50 + "\n"

            for light in data['lights']:
                state = light['state']
                status = "🟢" if state.get('is_on', False) else "🔴"
                brightness = state.get('brightness', 0)
                map_text += f"   {status} {light['ip']} (Brightness: {brightness})\n"

            map_text += "\n"

        map_widget.update(map_text)

    def update_status(self, message: str):
        """Update the status bar"""
        status = self.query_one("#status-text", Static)
        status.update(f"[{datetime.now().strftime('%H:%M:%S')}] {message}")

    async def action_discover(self):
        """Discover lights action"""
        await self.discover_lights()

    async def action_refresh(self):
        """Refresh light states"""
        self.update_status("🔄 Refreshing light states...")
        await self.manager.update_all_states()
        self.update_lights_table()
        self.update_network_map()
        self.update_status("✅ Light states refreshed")

    async def action_toggle_all(self):
        """Toggle all lights"""
        self.update_status("🔄 Toggling all lights...")

        try:
            # Determine if any lights are on
            any_on = any(state.get('is_on', False) for state in self.manager.light_states.values())

            tasks = []
            for light in self.manager.lights:
                if any_on:
                    tasks.append(light.turn_off())
                else:
                    tasks.append(light.turn_on())

            await asyncio.gather(*tasks, return_exceptions=True)
            await self.manager.update_all_states()
            self.update_lights_table()
            self.update_status("✅ All lights toggled")

        except Exception as e:
            self.update_status(f"❌ Error toggling lights: {e}")

    async def action_all_off(self):
        """Turn all lights off"""
        self.update_status("⚫ Turning all lights off...")

        try:
            tasks = [light.turn_off() for light in self.manager.lights]
            await asyncio.gather(*tasks, return_exceptions=True)
            await self.manager.update_all_states()
            self.update_lights_table()
            self.update_status("✅ All lights turned off")

        except Exception as e:
            self.update_status(f"❌ Error turning off lights: {e}")

    def action_show_map(self):
        """Show network map tab"""
        tabbed_content = self.query_one(TabbedContent)
        tabbed_content.active = "map"

    def on_data_table_row_selected(self, event: DataTable.RowSelected) -> None:
        """Handle light selection from table"""
        table = event.data_table
        row = table.get_row_at(event.cursor_row)
        light_ip = row[1]  # IP is in second column

        # Open control screen for selected light
        self.push_screen(LightControlScreen(light_ip, self.manager))

    def on_button_pressed(self, event: Button.Pressed) -> None:
        """Handle button presses"""
        if event.button.id == "discover-btn":
            asyncio.create_task(self.discover_lights())
        elif event.button.id == "refresh-btn":
            asyncio.create_task(self.action_refresh())
        elif event.button.id == "toggle-all-btn":
            asyncio.create_task(self.action_toggle_all())
        elif event.button.id == "all-off-btn":
            asyncio.create_task(self.action_all_off())

# CLI Interface
@click.group()
@click.version_option(version="1.0.0", prog_name="CandleCLI")
def cli():
    """🕯️ CandleCLI - Advanced Terminal Interface for Wiz Lights"""
    pass

@cli.command()
def tui():
    """Launch the Terminal User Interface"""
    app = CandleCLIApp()
    app.run()

@cli.command()
@click.option('--format', '-f', type=click.Choice(['table', 'json', 'simple']), default='table', help='Output format')
async def discover(format):
    """Discover and list all Wiz lights on the network"""
    manager = WizLightManager()

    with Progress(
        SpinnerColumn(),
        TextColumn("[progress.description]{task.description}"),
        console=console,
    ) as progress:
        task = progress.add_task("Discovering lights...", total=None)
        lights = await manager.discover_lights()
        progress.stop()

    if not lights:
        console.print("❌ No lights found", style="red")
        return

    if format == 'json':
        data = [{'ip': light.ip, 'state': manager.light_states.get(light.ip, {})} for light in lights]
        console.print_json(json.dumps(data, indent=2))
    elif format == 'simple':
        for light in lights:
            state = manager.light_states.get(light.ip, {})
            status = "ON" if state.get('is_on', False) else "OFF"
            console.print(f"{light.ip} - {status}")
    else:
        table = Table(title="🕯️ Discovered Wiz Lights")
        table.add_column("Status", style="bold")
        table.add_column("IP Address", style="cyan")
        table.add_column("Brightness", style="yellow")
        table.add_column("RGB", style="magenta")
        table.add_column("Scene")

        for light in lights:
            state = manager.light_states.get(light.ip, {})
            status = "🟢 ON" if state.get('is_on', False) else "🔴 OFF"
            rgb = state.get('rgb', (0, 0, 0))
            table.add_row(
                status,
                light.ip,
                str(state.get('brightness', 0)),
                f"({rgb[0]}, {rgb[1]}, {rgb[2]})",
                str(state.get('scene', 'None'))
            )

        console.print(table)

@cli.command()
@click.argument('ip')
@click.option('--brightness', '-b', type=int, help='Set brightness (1-255)')
@click.option('--rgb', '-c', type=str, help='Set RGB color (format: "r,g,b")')
@click.option('--scene', '-s', type=int, help='Set scene ID')
@click.option('--on/--off', default=None, help='Turn light on or off')
async def control(ip, brightness, rgb, scene, on):
    """Control a specific light by IP address"""
    light = wizlight(ip)

    try:
        if on is not None:
            if on:
                pilot_params = {}
                if brightness:
                    pilot_params['brightness'] = brightness
                if rgb:
                    r, g, b = map(int, rgb.split(','))
                    pilot_params['rgb'] = (r, g, b)
                if scene:
                    pilot_params['scene'] = scene

                pilot = PilotBuilder(**pilot_params) if pilot_params else PilotBuilder()
                await light.turn_on(pilot)
                console.print(f"✅ Light {ip} turned on", style="green")
            else:
                await light.turn_off()
                console.print(f"✅ Light {ip} turned off", style="green")
        else:
            # Just apply settings without changing power state
            pilot_params = {}
            if brightness:
                pilot_params['brightness'] = brightness
            if rgb:
                r, g, b = map(int, rgb.split(','))
                pilot_params['rgb'] = (r, g, b)
            if scene:
                pilot_params['scene'] = scene

            if pilot_params:
                pilot = PilotBuilder(**pilot_params)
                await light.turn_on(pilot)
                console.print(f"✅ Settings applied to light {ip}", style="green")
            else:
                console.print("❓ No settings specified", style="yellow")

    except Exception as e:
        console.print(f"❌ Error controlling light {ip}: {e}", style="red")

@cli.command()
async def toggle():
    """Toggle all lights on the network"""
    manager = WizLightManager()

    with Progress(
        SpinnerColumn(),
        TextColumn("[progress.description]{task.description}"),
        console=console,
    ) as progress:
        task = progress.add_task("Discovering lights...", total=None)
        lights = await manager.discover_lights()
        progress.update(task, description="Toggling lights...")

        if not lights:
            progress.stop()
            console.print("❌ No lights found", style="red")
            return

        # Determine action
        any_on = any(state.get('is_on', False) for state in manager.light_states.values())
        action = "off" if any_on else "on"

        tasks = []
        for light in lights:
            if action == "on":
                tasks.append(light.turn_on())
            else:
                tasks.append(light.turn_off())

        await asyncio.gather(*tasks, return_exceptions=True)
        progress.stop()

    console.print(f"✅ All lights turned {action}", style="green")

@cli.command()
async def map():
    """Show network topology map of lights"""
    manager = WizLightManager()

    with Progress(
        SpinnerColumn(),
        TextColumn("[progress.description]{task.description}"),
        console=console,
    ) as progress:
        task = progress.add_task("Mapping network...", total=None)
        await manager.discover_lights()
        progress.stop()

    if not manager.network_map:
        console.print("❌ No network data available", style="red")
        return

    console.print(Panel.fit("🗺️ Network Topology Map", style="bold cyan"))

    for network, data in manager.network_map.items():
        table = Table(title=f"Subnet: {network}/24 ({data['count']} lights)")
        table.add_column("Status", style="bold")
        table.add_column("IP Address", style="cyan")
        table.add_column("Last Octet", style="yellow")
        table.add_column("Brightness", style="green")

        for light in data['lights']:
            state = light['state']
            status = "🟢 ON" if state.get('is_on', False) else "🔴 OFF"
            table.add_row(
                status,
                light['ip'],
                str(light['last_octet']),
                str(state.get('brightness', 0))
            )

        console.print(table)
        console.print()

if __name__ == "__main__":
    # Handle async CLI commands
    import inspect

    def run_async_command(func):
        def wrapper(*args, **kwargs):
            if inspect.iscoroutinefunction(func):
                return asyncio.run(func(*args, **kwargs))
            return func(*args, **kwargs)
        return wrapper

    # Wrap async commands
    for command in cli.commands.values():
        if hasattr(command, 'callback') and inspect.iscoroutinefunction(command.callback):
            command.callback = run_async_command(command.callback)

    cli()