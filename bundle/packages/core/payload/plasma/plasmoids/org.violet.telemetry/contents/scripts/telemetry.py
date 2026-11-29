#!/usr/bin/env python3

from pathlib import Path
import time
import json

def read(path, default=""):
    try:
        return Path(path).read_text().strip()
    except OSError:
        return default

def cpu_sample():
    values = list(map(int, read("/proc/stat").splitlines()[0].split()[1:9]))
    return sum(values), values[3] + values[4]

total1, idle1 = cpu_sample()
time.sleep(0.2)
total2, idle2 = cpu_sample()

delta = total2 - total1
cpu = 100 * (1 - (idle2 - idle1) / delta) if delta else 0

mem = {}
for line in read("/proc/meminfo").splitlines():
    key, value = line.split(":", 1)
    mem[key] = int(value.split()[0])

ram = 100 * (1 - mem["MemAvailable"] / mem["MemTotal"])

def gpu_state(pci_root=Path("/sys/bus/pci/devices")):
    # Read PCI metadata only; never start nvidia-smi or open a GPU device.
    candidates = []
    for device in sorted(pci_root.glob("*")):
        if not read(device / "class").lower().startswith("0x03"):
            continue
        state = read(device / "power_state", "unknown")
        if state == "unknown":
            continue
        boot = read(device / "boot_vga")
        vendor = read(device / "vendor").lower()
        candidates.append((boot == "0", vendor == "0x10de", state))
    # Prefer a secondary graphics adapter, then NVIDIA when several exist.
    return max(candidates, key=lambda item: item[:2])[2] if candidates else "unknown"


def battery_state(supply_root=Path("/sys/class/power_supply")):
    batteries = [p for p in sorted(supply_root.glob("*"))
                 if read(p / "type") == "Battery"
                 and read(p / "scope") != "Device"
                 and read(p / "present", "1") != "0"]
    if not batteries:
        return "Unknown", None
    statuses = [read(p / "status", "Unknown") for p in batteries]
    status = ("Discharging" if "Discharging" in statuses else
              "Charging" if "Charging" in statuses else
              "Full" if all(s == "Full" for s in statuses) else statuses[0])
    powers = []
    for battery, state in zip(batteries, statuses):
        if state != "Discharging":
            continue
        try:
            powers.append(abs(int(read(battery / "power_now"))) / 1e6)
        except ValueError:
            try:
                current = int(read(battery / "current_now"))
                voltage = int(read(battery / "voltage_now"))
                powers.append(abs(current * voltage) / 1e12)
            except ValueError:
                return status, None
    return status, round(sum(powers), 1) if powers else None


gpu = gpu_state()
status, watts = battery_state()

print(json.dumps({
    "cpu": round(cpu),
    "ram": round(ram),
    "gpu": gpu,
    "watts": watts,
    "battery_status": status
}))
