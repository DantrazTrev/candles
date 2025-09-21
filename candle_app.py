#!/usr/bin/env python3
"""
Candle App - macOS GUI for Wiz Light Control
Advanced control interface for Wiz smart lights
"""

import tkinter as tk
from tkinter import ttk, messagebox
import asyncio
import threading
from pywizlight import wizlight, discovery, PilotBuilder
import json
import os

class CandleApp:
    def __init__(self, root):
        self.root = root
        self.root.title("🕯️ Candle App - Wiz Light Control")
        self.root.geometry("600x700")
        self.root.configure(bg='#2c2c2c')

        # Light management
        self.lights = []
        self.selected_light = None
        self.config_file = os.path.expanduser("~/candle_app_config.json")

        # Wiz light modes/scenes
        self.scenes = {
            "Ocean": 1, "Romance": 2, "Sunset": 3, "Party": 4, "Fireplace": 5,
            "Cozy": 6, "Forest": 7, "Pastel Colors": 8, "Wake up": 9, "Bedtime": 10,
            "Warm White": 11, "Daylight": 12, "Cool white": 13, "Night light": 14,
            "Focus": 15, "Relax": 16, "True colors": 17, "TV time": 18, "Plantgrowth": 19,
            "Spring": 20, "Summer": 21, "Fall": 22, "Deepdive": 23, "Jungle": 24,
            "Mojito": 25, "Club": 26, "Christmas": 27, "Halloween": 28, "Candlelight": 29,
            "Golden white": 30, "Pulse": 31, "Steampunk": 32
        }

        self.setup_ui()
        self.load_config()

        # Start discovery in background
        threading.Thread(target=self.discover_lights_thread, daemon=True).start()

    def setup_ui(self):
        # Title
        title_frame = tk.Frame(self.root, bg='#2c2c2c')
        title_frame.pack(pady=10)

        title_label = tk.Label(title_frame, text="🕯️ Candle App",
                              font=('SF Pro Display', 24, 'bold'),
                              fg='#ff6b35', bg='#2c2c2c')
        title_label.pack()

        subtitle_label = tk.Label(title_frame, text="Wiz Light Control Center",
                                 font=('SF Pro Display', 12),
                                 fg='#cccccc', bg='#2c2c2c')
        subtitle_label.pack()

        # Quick Actions Frame
        quick_frame = tk.LabelFrame(self.root, text="Quick Actions",
                                   font=('SF Pro Display', 14, 'bold'),
                                   fg='#ff6b35', bg='#2c2c2c', bd=2)
        quick_frame.pack(pady=10, padx=20, fill='x')

        btn_frame = tk.Frame(quick_frame, bg='#2c2c2c')
        btn_frame.pack(pady=10)

        # Quick action buttons
        self.toggle_btn = tk.Button(btn_frame, text="🔄 Toggle All",
                                   font=('SF Pro Display', 12, 'bold'),
                                   bg='#ff6b35', fg='white',
                                   command=self.toggle_all_lights,
                                   relief='flat', padx=20, pady=8)
        self.toggle_btn.grid(row=0, column=0, padx=5)

        self.refresh_btn = tk.Button(btn_frame, text="🔍 Discover",
                                    font=('SF Pro Display', 12, 'bold'),
                                    bg='#4CAF50', fg='white',
                                    command=self.discover_lights_thread,
                                    relief='flat', padx=20, pady=8)
        self.refresh_btn.grid(row=0, column=1, padx=5)

        self.all_off_btn = tk.Button(btn_frame, text="⚫ All Off",
                                    font=('SF Pro Display', 12, 'bold'),
                                    bg='#f44336', fg='white',
                                    command=self.all_lights_off,
                                    relief='flat', padx=20, pady=8)
        self.all_off_btn.grid(row=0, column=2, padx=5)

        # Lights List Frame
        lights_frame = tk.LabelFrame(self.root, text="Discovered Lights",
                                    font=('SF Pro Display', 14, 'bold'),
                                    fg='#ff6b35', bg='#2c2c2c', bd=2)
        lights_frame.pack(pady=10, padx=20, fill='both', expand=True)

        # Lights listbox with scrollbar
        list_frame = tk.Frame(lights_frame, bg='#2c2c2c')
        list_frame.pack(fill='both', expand=True, padx=10, pady=10)

        self.lights_listbox = tk.Listbox(list_frame, font=('Monaco', 11),
                                        bg='#3c3c3c', fg='#cccccc',
                                        selectbackground='#ff6b35',
                                        selectforeground='white',
                                        relief='flat', bd=5)
        self.lights_listbox.pack(side='left', fill='both', expand=True)

        scrollbar = tk.Scrollbar(list_frame, orient='vertical')
        scrollbar.pack(side='right', fill='y')

        self.lights_listbox.config(yscrollcommand=scrollbar.set)
        scrollbar.config(command=self.lights_listbox.yview)

        self.lights_listbox.bind('<<ListboxSelect>>', self.on_light_select)

        # Control Frame
        control_frame = tk.LabelFrame(self.root, text="Light Control",
                                     font=('SF Pro Display', 14, 'bold'),
                                     fg='#ff6b35', bg='#2c2c2c', bd=2)
        control_frame.pack(pady=10, padx=20, fill='x')

        # Brightness control
        brightness_frame = tk.Frame(control_frame, bg='#2c2c2c')
        brightness_frame.pack(pady=10, padx=10, fill='x')

        tk.Label(brightness_frame, text="💡 Brightness:",
                font=('SF Pro Display', 12), fg='#cccccc', bg='#2c2c2c').pack(side='left')

        self.brightness_var = tk.IntVar(value=255)
        self.brightness_scale = tk.Scale(brightness_frame, from_=1, to=255,
                                        orient='horizontal', variable=self.brightness_var,
                                        bg='#3c3c3c', fg='#cccccc',
                                        highlightbackground='#2c2c2c',
                                        troughcolor='#ff6b35', relief='flat',
                                        command=self.on_brightness_change)
        self.brightness_scale.pack(side='right', fill='x', expand=True, padx=10)

        # Scene/Mode control
        scene_frame = tk.Frame(control_frame, bg='#2c2c2c')
        scene_frame.pack(pady=10, padx=10, fill='x')

        tk.Label(scene_frame, text="🎨 Scene:",
                font=('SF Pro Display', 12), fg='#cccccc', bg='#2c2c2c').pack(side='left')

        self.scene_var = tk.StringVar(value="Daylight")
        self.scene_combo = ttk.Combobox(scene_frame, textvariable=self.scene_var,
                                       values=list(self.scenes.keys()),
                                       state='readonly', font=('SF Pro Display', 10))
        self.scene_combo.pack(side='right', fill='x', expand=True, padx=10)
        self.scene_combo.bind('<<ComboboxSelected>>', self.on_scene_change)

        # RGB control
        rgb_frame = tk.Frame(control_frame, bg='#2c2c2c')
        rgb_frame.pack(pady=10, padx=10, fill='x')

        tk.Label(rgb_frame, text="🌈 RGB:",
                font=('SF Pro Display', 12), fg='#cccccc', bg='#2c2c2c').pack()

        rgb_controls = tk.Frame(rgb_frame, bg='#2c2c2c')
        rgb_controls.pack(fill='x', pady=5)

        # R, G, B sliders
        self.red_var = tk.IntVar(value=255)
        self.green_var = tk.IntVar(value=255)
        self.blue_var = tk.IntVar(value=255)

        for i, (color, var, color_code) in enumerate([('R', self.red_var, '#ff4444'),
                                                     ('G', self.green_var, '#44ff44'),
                                                     ('B', self.blue_var, '#4444ff')]):
            frame = tk.Frame(rgb_controls, bg='#2c2c2c')
            frame.pack(side='left', fill='x', expand=True, padx=2)

            tk.Label(frame, text=color, font=('SF Pro Display', 10, 'bold'),
                    fg=color_code, bg='#2c2c2c').pack()

            scale = tk.Scale(frame, from_=0, to=255, orient='vertical',
                           variable=var, bg='#3c3c3c', fg='#cccccc',
                           highlightbackground='#2c2c2c', troughcolor=color_code,
                           relief='flat', command=self.on_rgb_change)
            scale.pack(fill='y', expand=True)

        # Status bar
        self.status_var = tk.StringVar(value="Ready")
        status_bar = tk.Label(self.root, textvariable=self.status_var,
                             font=('SF Pro Display', 10), fg='#cccccc',
                             bg='#1c1c1c', relief='sunken', anchor='w')
        status_bar.pack(side='bottom', fill='x')

    def discover_lights_thread(self):
        """Run light discovery in a separate thread"""
        def run_discovery():
            asyncio.run(self.discover_lights())

        threading.Thread(target=run_discovery, daemon=True).start()

    async def discover_lights(self):
        """Discover Wiz lights on the network"""
        self.status_var.set("🔍 Discovering lights...")
        try:
            bulbs = await discovery.discover_lights(broadcast_space="255.255.255.255")
            self.lights = bulbs

            # Update UI in main thread
            self.root.after(0, self.update_lights_list)
            self.root.after(0, lambda: self.status_var.set(f"✅ Found {len(bulbs)} lights"))

        except Exception as e:
            self.root.after(0, lambda: self.status_var.set(f"❌ Discovery failed: {e}"))

    def update_lights_list(self):
        """Update the lights listbox"""
        self.lights_listbox.delete(0, tk.END)
        for i, light in enumerate(self.lights):
            self.lights_listbox.insert(tk.END, f"💡 {light.ip}")

    def on_light_select(self, event):
        """Handle light selection"""
        selection = self.lights_listbox.curselection()
        if selection:
            index = selection[0]
            self.selected_light = self.lights[index]
            self.status_var.set(f"Selected light: {self.selected_light.ip}")

    def toggle_all_lights(self):
        """Toggle all lights"""
        def run_toggle():
            asyncio.run(self._toggle_all_lights())

        threading.Thread(target=run_toggle, daemon=True).start()

    async def _toggle_all_lights(self):
        """Async toggle all lights"""
        if not self.lights:
            self.root.after(0, lambda: self.status_var.set("❌ No lights found"))
            return

        self.root.after(0, lambda: self.status_var.set("🔄 Toggling all lights..."))

        try:
            # Check current states
            states = []
            for light in self.lights:
                try:
                    await light.updateState()
                    is_on = light.state.get_state() if light.state else False
                    states.append(is_on)
                except:
                    states.append(False)

            # Determine action
            any_on = any(states)
            action = "off" if any_on else "on"

            # Execute toggle
            tasks = []
            for light in self.lights:
                if action == "on":
                    tasks.append(light.turn_on())
                else:
                    tasks.append(light.turn_off())

            await asyncio.gather(*tasks, return_exceptions=True)
            self.root.after(0, lambda: self.status_var.set(f"✅ All lights turned {action}"))

        except Exception as e:
            self.root.after(0, lambda: self.status_var.set(f"❌ Toggle failed: {e}"))

    def all_lights_off(self):
        """Turn all lights off"""
        def run_off():
            asyncio.run(self._all_lights_off())

        threading.Thread(target=run_off, daemon=True).start()

    async def _all_lights_off(self):
        """Async turn all lights off"""
        if not self.lights:
            self.root.after(0, lambda: self.status_var.set("❌ No lights found"))
            return

        self.root.after(0, lambda: self.status_var.set("⚫ Turning all lights off..."))

        try:
            tasks = [light.turn_off() for light in self.lights]
            await asyncio.gather(*tasks, return_exceptions=True)
            self.root.after(0, lambda: self.status_var.set("✅ All lights turned off"))
        except Exception as e:
            self.root.after(0, lambda: self.status_var.set(f"❌ Failed to turn off lights: {e}"))

    def on_brightness_change(self, value):
        """Handle brightness change"""
        if self.selected_light:
            def run_brightness():
                asyncio.run(self._set_brightness(int(value)))

            threading.Thread(target=run_brightness, daemon=True).start()

    async def _set_brightness(self, brightness):
        """Set brightness for selected light"""
        try:
            pilot = PilotBuilder(brightness=brightness)
            await self.selected_light.turn_on(pilot)
            self.root.after(0, lambda: self.status_var.set(f"💡 Brightness set to {brightness}"))
        except Exception as e:
            self.root.after(0, lambda: self.status_var.set(f"❌ Brightness change failed: {e}"))

    def on_scene_change(self, event):
        """Handle scene change"""
        if self.selected_light:
            scene_name = self.scene_var.get()
            scene_id = self.scenes.get(scene_name)

            def run_scene():
                asyncio.run(self._set_scene(scene_id))

            threading.Thread(target=run_scene, daemon=True).start()

    async def _set_scene(self, scene_id):
        """Set scene for selected light"""
        try:
            pilot = PilotBuilder(scene=scene_id)
            await self.selected_light.turn_on(pilot)
            self.root.after(0, lambda: self.status_var.set(f"🎨 Scene applied"))
        except Exception as e:
            self.root.after(0, lambda: self.status_var.set(f"❌ Scene change failed: {e}"))

    def on_rgb_change(self, value):
        """Handle RGB change"""
        if self.selected_light:
            def run_rgb():
                asyncio.run(self._set_rgb())

            threading.Thread(target=run_rgb, daemon=True).start()

    async def _set_rgb(self):
        """Set RGB for selected light"""
        try:
            rgb = (self.red_var.get(), self.green_var.get(), self.blue_var.get())
            pilot = PilotBuilder(rgb=rgb)
            await self.selected_light.turn_on(pilot)
            self.root.after(0, lambda: self.status_var.set(f"🌈 RGB set to {rgb}"))
        except Exception as e:
            self.root.after(0, lambda: self.status_var.set(f"❌ RGB change failed: {e}"))

    def load_config(self):
        """Load app configuration"""
        try:
            if os.path.exists(self.config_file):
                with open(self.config_file, 'r') as f:
                    config = json.load(f)
                    # Load saved settings if needed
        except Exception as e:
            print(f"Error loading config: {e}")

    def save_config(self):
        """Save app configuration"""
        try:
            config = {
                'last_brightness': self.brightness_var.get(),
                'last_scene': self.scene_var.get(),
                'window_geometry': self.root.geometry()
            }
            with open(self.config_file, 'w') as f:
                json.dump(config, f, indent=2)
        except Exception as e:
            print(f"Error saving config: {e}")

    def on_closing(self):
        """Handle app closing"""
        self.save_config()
        self.root.destroy()

def main():
    root = tk.Tk()
    app = CandleApp(root)
    root.protocol("WM_DELETE_WINDOW", app.on_closing)
    root.mainloop()

if __name__ == "__main__":
    main()