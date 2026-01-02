import time
import os
import sys
import pyautogui
from pynput import mouse, keyboard
from datetime import datetime

# --- CONFIGURATION ---
# Create a logs folder relative to this script
OUTPUT_FOLDER = os.path.join(os.path.dirname(__file__), "cognitive_trail_logs")

if not os.path.exists(OUTPUT_FOLDER):
    os.makedirs(OUTPUT_FOLDER)

print(f"🔴 PMCR-O RECORDER STARTED.")
print(f"📂 Saving evidence to: {OUTPUT_FOLDER}")
print("   - Captures screen on every CLICK and ENTER key.")
print("   - Press ESC to stop.")

def take_snapshot(action_name):
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S_%f")
    filename = f"{OUTPUT_FOLDER}/step_{timestamp}_{action_name}.png"
    try:
        pyautogui.screenshot(filename)
        print(f"📸 Captured: {action_name}")
    except Exception as e:
        print(f"⚠️ Snapshot failed: {e}")

# --- LISTENERS ---
def on_click(x, y, button, pressed):
    if pressed:
        # Take shot BEFORE the click action fully processes
        take_snapshot("click")

def on_press(key):
    try:
        if key == keyboard.Key.enter:
            take_snapshot("enter_key")
        if key == keyboard.Key.esc:
            print("🛑 RECORDING STOPPED")
            # Stop listener
            return False
    except AttributeError:
        pass

# Start Listening
with mouse.Listener(on_click=on_click) as m_listener, \
     keyboard.Listener(on_press=on_press) as k_listener:
    m_listener.join()
    k_listener.join()