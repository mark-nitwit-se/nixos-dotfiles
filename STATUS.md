# ThinkPad T490 Configuration

## Current Status (2026-01-25)

<!-- Test change for webhook testing -->

**System is working well with Niri + Noctalia desktop environment.**

### Recent Changes (2026-01-25)
- Added Noctalia plugins: Catwalk (CPU cat), Tailscale status
  - Plugin widget IDs use `plugin:` prefix (e.g., `plugin:catwalk`)
- Configured Fuzzel launcher with Nord theme
- Added user to `video` group for camera access
- Added packages: btop, wl-clipboard, libnotify
- Fixed deprecated NixOS options (logind, git, swayidle, pkgs.system)
- Repository published to GitHub: https://github.com/nitwit-se/nixos-dotfiles

### Pending
- Camera: Requires logout/login after adding to video group
- 26 zombie processes from speech-dispatcher and Noctalia "Command Spawner" - harmless, clear on reboot

### Known Issues
- Noctalia shell uses ~13% CPU (may be normal for animated widgets)
- One USB-C port has faulty power delivery (see below)

---

## Historical Notes

---

## USB-C Port Issues (THEORY - 2026-01-21 Evening)

**Observed behavior suggesting one USB-C port may have partial failure:**

**Port identification:**
- ThinkPad T490 has 2 USB-C ports (Thunderbolt 3)
- One port appears to work normally (currently has 65W charger, charging at 37.52W)
- Other port shows intermittent issues

**Symptoms on problematic port:**
- USB Power Delivery negotiates incorrectly (only 15W profiles instead of full 65W)
- Yubikey detected but fails to enumerate (USB error -71: EPROTO)
- ASUS portable monitor DOES work (DisplayPort data works)
- LG UltraFine connected but only advertises 15W power (should be 60W)

**Working port behavior:**
- 65W charger properly detected with 6 power profiles up to 20V @ 3.25A
- Currently charging battery at 37.52W
- Full USB-C functionality appears normal

**Theory:** One USB-C port has:
- ✅ Working USB data lines (display works)
- ❌ Faulty USB Power Delivery negotiation
- ❌ Unreliable USB device enumeration

**Action:** Use the working USB-C port for charging and power-critical devices until further testing confirms the issue.

---

---

## Power Management Update (2026-01-21 Evening)

**Problem:** TLP configuration was extremely aggressive, designed for Razer Blade gaming laptop with poor battery life. ThinkPad T490 doesn't need such restrictions.

**Changes made to configuration.nix (lines 191-218):**

**Before (Razer Blade settings):**
- CPU max performance: 50% AC, 30% battery
- CPU turbo boost: Disabled on both AC and battery
- Dynamic HWP boost: Disabled
- CPU governor: `performance` on AC, `powersave` on battery
- Energy policy: `performance` AC, `power` battery (very aggressive)
- Battery charge thresholds: 60%-80%

**After (ThinkPad T490 optimized):**
- CPU max performance: 100% on both AC and battery ✓
- CPU turbo boost: Enabled on both AC and battery ✓
- CPU governor: `powersave` on both (Intel HWP recommended) ✓
- Energy policy: `balance_performance` AC, `balance_power` battery ✓
- Battery charge thresholds: 75%-80% ✓

**Result:** Full CPU performance available (400 MHz - 4.6 GHz range), turbo boost enabled for responsive performance, while still maintaining good battery life through Intel's smart frequency scaling.

---

# Hardware Migration: Thinkpad 490 USB-C Display Fix - 2026-01-21

## Problem
After moving SSD from Razer Blade (with NVIDIA RTX 2070) to Thinkpad 490 (Intel-only):
- Main USB-C display (LG UltraFine 4K) not working
- Only ASUS MB16ACM portable monitor working
- System attempting to load NVIDIA drivers on hardware without NVIDIA GPU

## Root Cause Analysis

### Initial Issue (RESOLVED)
Configuration.nix still contained Razer Blade NVIDIA settings:
- `services.xserver.videoDrivers = [ "modesetting" "nvidia" ]`
- Full `hardware.nvidia` configuration block with Prime offload
- NVIDIA-specific kernel parameters and TLP settings
- System logs showing: `NVRM: No NVIDIA GPU found.`

**Resolution:** Removed all NVIDIA configuration from configuration.nix

### Current Issue: LG UltraFine 4K Not Detected

**Hardware:**
- **GPU**: Intel UHD Graphics 620 (WhiskeyLake-U GT2) 
- **Monitor**: LG UltraFine 4K (connected via Thunderbolt 3/USB-C)
- **All displays must be driven by Intel i915 driver**

**Diagnostic Findings (2026-01-21 18:50):**
- Thunderbolt device **IS detected and authorized**: `boltctl list` shows "LG Electronics UltraFine 4K" connected at 40 Gb/s
- USB devices working: Audio and Control HID devices enumerate properly
- **DisplayPort output NOT detected**: `xrandr` does not show the LG display
- DP-2 port shows as "disconnected" with no EDID data
- Kernel logs show: `thunderbolt 0-1: LG Electronics UltraFine 4K`

**Root Cause:**
LG UltraFine displays have known compatibility issues with Linux. The Thunderbolt connection works, but DisplayPort Alt Mode tunneling is not being established. This requires specific kernel parameters and i915 module options.

## Solution Applied (2026-01-21 Session 2)

### Phase 1 - NVIDIA Removal (COMPLETED)
1. **Line 89**: Changed videoDrivers
   ```nix
   services.xserver.videoDrivers = [ "modesetting" ];  # Intel-only
   ```

2. **Lines 109-132**: Removed entire NVIDIA hardware block

3. **Line 207**: Cleaned up TLP settings

### Phase 2 - LG UltraFine 4K Support (IN PROGRESS)

Added the following configuration to force DisplayPort detection:

1. **Kernel Parameters** (added after line 27):
   ```nix
   boot.kernelParams = [ 
     "video=DP-2:e"  # Force enable DP-2 port
   ];
   ```

2. **i915 Module Options** (added after line 27):
   ```nix
   boot.kernelModules = [ "i915" ];
   boot.extraModprobeConfig = ''
     options i915 enable_dp_mst=1 enable_fbc=1 enable_psr=0
   '';
   ```
   - `enable_dp_mst=1`: Enables DisplayPort Multi-Stream Transport
   - `enable_fbc=1`: Enables framebuffer compression
   - `enable_psr=0`: Disables Panel Self Refresh (known to cause issues with some displays)

3. **Thunderbolt Service** (added after line 283):
   ```nix
   services.hardware.bolt.enable = true;
   ```

### Current Configuration:
```nix
# Intel-only graphics (Thinkpad 490)
services.xserver.videoDrivers = [ "modesetting" ];
hardware.graphics.enable = true;
hardware.graphics.enable32Bit = true;

# Intel hardware video acceleration
hardware.graphics.extraPackages = with pkgs; [
  intel-media-driver    # VAAPI for Intel (broadwell+)
  intel-vaapi-driver    # Older VAAPI driver (fallback)
];

# Kernel parameters for LG UltraFine 4K
boot.kernelParams = [ "video=DP-2:e" ];
boot.extraModprobeConfig = ''
  options i915 enable_dp_mst=1 enable_fbc=1 enable_psr=0
'';

# Thunderbolt support
services.hardware.bolt.enable = true;
```

## Next Steps - REBUILD REQUIRED
1. Rebuild: `sudo nixos-rebuild switch --flake /home/mark/.dotfiles#default`
2. **Reboot system** (kernel parameters require reboot)
3. Verify display detection: `xrandr`
4. Check for DP-2: `cat /sys/class/drm/card1-DP-2/status` (should show "connected")

## Current State (Before Rebuild)
- **GPU**: Intel UHD Graphics 620 (00:02.0)
- **Driver**: i915 kernel module
- **Displays working**:
  - eDP-1: Built-in laptop display (2560x1440) ✓
  - DP-1: ASUS MB16ACM portable monitor (1920x1080) ✓
- **Displays NOT working**:
  - LG UltraFine 4K: Thunderbolt connected but DisplayPort not detected ✗

## Expected After Rebuild
- LG UltraFine 4K should appear as DP-2 (or DP-3) in `xrandr`
- All three displays functional (laptop + ASUS + LG)

## Alternative Troubleshooting (If Still Not Working After Reboot)

1. **Hot-plug test**: Disconnect and reconnect LG UltraFine, then run:
   ```bash
   xrandr --auto
   ```

2. **Enable DRM debugging** (if needed):
   ```nix
   boot.kernelParams = [ "video=DP-2:e" "drm.debug=0x1e" ];
   ```

3. **Check for cable issues**: LG UltraFine requires Thunderbolt 3 cable with DisplayPort Alt Mode support

4. **Force port reset**:
   ```nix
   boot.kernelParams = [ "video=DP-2:D" ];  # Disable first
   # Then after one reboot, change to:
   boot.kernelParams = [ "video=DP-2:e" ];  # Enable
   ```

## References
- LG UltraFine 4K is designed for macOS but can work on Linux with proper configuration
- Known issues with DisplayPort Alt Mode over Thunderbolt on some Linux systems
- i915 driver may need explicit MST and PSR configuration for this display

---

# NVIDIA Power Management Investigation - 2026-01-09
## NOTE: This section refers to the PREVIOUS hardware (Razer Blade with NVIDIA RTX 2070)
## All NVIDIA configuration has been removed for Thinkpad 490

## Problem
- Battery life only ~2 hours
- NVIDIA RTX 2070 Mobile not entering power-saving state
- GPU drawing 9.5W even when idle (P8 state)

## RESOLVED - Session 4 Verification (2026-01-09)

**Status: SUCCESS** - NVIDIA GPU fully disabled, running on Intel-only.

### Verification Results:
| Check | Result | Status |
|-------|--------|--------|
| NVIDIA driver loaded | No (only `i2c_nvidia_gpu` for USB-C PD) | ✓ |
| GPU power state | **D3cold** (fully powered off) | ✓ |
| GPU runtime status | **suspended** | ✓ |
| Intel video accel | **Intel iHD driver working** | ✓ |

### Actual Output:
```bash
$ lsmod | grep nvidia
i2c_nvidia_gpu         12288  0
i2c_ccgx_ucsi          12288  1 i2c_nvidia_gpu
# Note: i2c_nvidia_gpu is harmless - just USB-C PD communication, not GPU driver

$ cat /sys/bus/pci/devices/0000:01:00.0/power_state
D3cold

$ cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status
suspended

$ vainfo
libva info: VA-API version 1.22.0
libva info: Driver version: Intel iHD driver for Intel(R) Gen Graphics - 25.3.4
```

### Power Savings:
- **Before:** GPU drawing ~9.5W idle, ~2 hour battery life
- **After:** GPU in D3cold (~0W), Intel handling all graphics
- **Expected battery life:** 4-6+ hours

### Optional Cleanup:
To also blacklist `i2c_nvidia_gpu`, add to `boot.blacklistedKernelModules`:
```nix
boot.blacklistedKernelModules = [ "nvidia" "nvidia_uvm" "nvidia_drm" "nvidia_modeset" "nouveau" "i2c_nvidia_gpu" ];
```

---

## Session 3 Findings

### RTD3 "Not supported" after reboot:
After rebuilding and rebooting with `finegrained = true`, RTD3 still showed "Not supported":
```
Runtime D3 status:          Not supported
Video Memory:               Active
```

### Root Cause:
**RTX 2070 Max-Q only supports coarse-grained RTD3, not fine-grained.**

Research from Arch Linux forums confirmed that Turing mobile GPUs (RTX 20 series Max-Q)
only support coarse-grained power management:
- Fine-grained (0x02): ~1W - NOT SUPPORTED on this hardware
- Coarse-grained (0x01): ~4W - SUPPORTED

When we set `NVreg_DynamicPowerManagement=0x02`, the driver reports "Not supported"
because fine-grained mode isn't available.

### New Approach: Disable NVIDIA Completely
Since RTX 2070 Max-Q only supports coarse-grained (~4W, not ~1W), and user doesn't need
dGPU on Linux (dual-boots Windows for gaming), we're disabling NVIDIA entirely.

**Changes made:**
```nix
# Switched to Intel-only
services.xserver.videoDrivers = [ "modesetting" ];

# Blacklist all NVIDIA modules
boot.blacklistedKernelModules = [ "nvidia" "nvidia_uvm" "nvidia_drm" "nvidia_modeset" "nouveau" ];

# Intel hardware video acceleration
hardware.graphics.extraPackages = with pkgs; [
  intel-media-driver
  vaapiIntel
];
```

### Expected Result:
- NVIDIA GPU won't load any drivers, will stay in D3cold (~0W)
- Intel iGPU handles all graphics
- ~~USB-C external displays via Thunderbolt should still work (Intel path)~~ **TESTED: Does NOT work**
- HDMI external displays won't work (wired to NVIDIA)
- Significant battery improvement (estimated 4-6+ hours vs 2 hours)

### Important Finding (2026-01-09):
**USB-C external displays do NOT work in Intel-only mode.** Both USB-C and HDMI external
display outputs are wired through the NVIDIA GPU on this laptop. To use any external
display, NVIDIA drivers must be loaded.

### Verification After Reboot:
```bash
# 1. Confirm NVIDIA modules not loaded
lsmod | grep nvidia
# Expected: empty (no output)

# 2. Check GPU PCI power state
cat /sys/bus/pci/devices/0000:01:00.0/power_state
# Expected: D3cold or D3hot

# 3. Check runtime status
cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status
# Expected: suspended

# 4. Test Intel graphics
glxinfo | grep "OpenGL renderer"
# Expected: "Mesa Intel..." (not NVIDIA)

# 5. Test video acceleration
vainfo
# Expected: Shows Intel iHD or i965 driver
```

### If USB-C Display Doesn't Work:
The Thunderbolt USB-C should work independently of NVIDIA. If issues occur:
1. Check `dmesg | grep -i thunderbolt`
2. May need to re-authorize Thunderbolt device in GNOME Settings > Thunderbolt

---

## Session 2 Findings

### Why RTD3 wasn't working after reboot:

1. **TLP was overriding power/control settings**
   - TLP default `RUNTIME_PM_ON_AC="on"` was setting GPU power/control to "on"
   - This prevented runtime PM despite udev rules trying to set it to "auto"
   - Verified: `/sys/bus/pci/devices/0000:01:00.0/power/control` was "on"

2. **Kernel parameter wasn't on cmdline**
   - `NVreg_DynamicPowerManagement=0x02` was only in modprobe.d
   - Should be on kernel cmdline to ensure early application

### Changes Made:
```nix
# Added to TLP settings:
RUNTIME_PM_ON_AC = "auto";
RUNTIME_PM_ON_BAT = "auto";
RUNTIME_PM_DRIVER_DENYLIST = "mei_me nouveau radeon nvidia";

# Added kernel param:
boot.kernelParams = [ "nvidia.NVreg_DynamicPowerManagement=0x02" ];
```

## Hardware
- **GPU**: NVIDIA GeForce RTX 2070 Mobile / Max-Q (TU106M, Turing)
- **PCI Address**: 01:00.0
- **Intel iGPU**: 00:02.0

## Root Cause Found
The `finegrained = true` setting was added to configuration.nix, but the system was running an older generation that didn't include the critical nvidia modprobe option.

### Current running system (MISSING RTD3):
```
/nix/store/xwvvisfx55a79ai1nl82rhv6xsggmx9g-nixos-system-nixos-26.05.20260105.9f0c42f
```
- modprobe.d/nixos.conf does NOT contain `NVreg_DynamicPowerManagement=0x02`
- udev rules do NOT contain NVIDIA power/control rules

### New build (HAS RTD3):
```
/nix/store/xjgh7lr3rznawzi0zi3qz3kr7g6wghrq-nixos-system-nixos-26.05.20260105.9f0c42f
```
- modprobe.d/nixos.conf contains: `options nvidia "NVreg_DynamicPowerManagement=0x02"`
- udev rules contain proper power/control bindings for NVIDIA devices

## Configuration (configuration.nix lines 109-126)
```nix
hardware.nvidia = {
  modesetting.enable = true;
  powerManagement = {
    enable = true;
    finegrained = true;  # Enable RTD3 - GPU powers down when idle
  };
  open = false;
  prime = {
    sync.enable = false;
    offload.enable = true;
    offload.enableOffloadCmd = true;
    nvidiaBusId = "PCI:1:0:0";
    intelBusId  = "PCI:0:2:0";
  };
};
```

## Fix Required
```bash
sudo nixos-rebuild switch --flake .
sudo reboot
```

## Verification After Reboot

### 1. Check RTD3 is enabled
```bash
cat /proc/driver/nvidia/gpus/0000:01:00.0/power
# Expected: "Runtime D3 status: Enabled (fine-grained)"
```

### 2. Check GPU runtime status (wait ~30 seconds for GPU to idle)
```bash
cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status
# Expected: "suspended" when idle, "active" when in use
```

### 3. Check power draw
```bash
nvidia-smi --query-gpu=power.draw --format=csv
# Expected: Very low or N/A when suspended
```

### 4. Check modprobe option was applied
```bash
cat /sys/module/nvidia/parameters/NVreg_DynamicPowerManagement
# Expected: 0x02
```

### 5. Check udev rules are present
```bash
grep "power/control" /etc/udev/rules.d/99-local.rules
# Expected: ACTION=="bind" rules for NVIDIA devices
```

## If RTD3 Still Not Working After Reboot

1. **Check if something is holding GPU active:**
   ```bash
   lsof /dev/nvidia* 2>/dev/null
   ```

2. **Force power control to auto:**
   ```bash
   echo auto | sudo tee /sys/bus/pci/devices/0000:01:00.0/power/control
   ```

3. **Check all NVIDIA sub-devices (audio, USB, etc.):**
   ```bash
   for dev in /sys/bus/pci/devices/0000:01:00.*/power/control; do
     echo "$dev: $(cat $dev)"
   done
   ```

## Notes
- RTD3 requires the NVIDIA driver module parameter set at load time (hence reboot needed)
- Turing GPUs (RTX 20 series) support RTD3 with proprietary drivers
- S0ix (Modern Standby) is not supported by this platform, but RTD3 should still work
- GPU should drop to near 0W when suspended (vs 9.5W currently)

## Previous Attempts
- Disabled powertop (services.powerManagement.powertop.enable = false)
- Enabled TLP with conservative CPU settings
- These didn't help because the core issue was RTD3 not being enabled
