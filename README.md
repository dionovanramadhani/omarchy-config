# Omarchy Linux Full System Configuration & Dotfiles

> **Author**: Dionovan  
> **Target OS**: Omarchy Linux (Arch Linux + Hyprland)  
> **Theme**: Gruvbox (`#282828` dark aesthetic with `#d4be98` foreground and `#7daea3` accent)  
> **Default Shell**: Zsh (`/usr/bin/zsh`)  
> **Default Terminal**: Kitty (`JetBrainsMono Nerd Font 13.0`, opacity `0.95`, blur `45`, CSI-u pass-through)

This repository contains the **complete Omarchy system configuration** customized from the ground up: top status bar (Quickshell menubar), visual window switcher (`Alt + Tab`), application launcher / menu, keyboard & mouse shortcuts, terminal emulator configs, shell environment, Limine bootloader, and the complete list of installed system applications.

---

## System Configuration Overview

### 1. Menubar / Top Bar (Quickshell Shell)
Configuration files stored at:
- `config/omarchy/shell.json`
- `config/omarchy/shell.toml`
- `config/omarchy/plugins/`

**Bar Layout:**
- **Left Side:**
  1. `dionovan.menu` — Application launcher button featuring a clean, contrast Arch Linux logo.
  2. `omarchy.workspaces` — Active workspace indicators.
  3. `dionovan.open-apps` — Displays the application name of the currently focused window only (no icon).
- **Right Side:**
  1. `dionovan.active-layout` — Displays the active workspace layout (`󰖯 Monocle` or `󰙀 Tiled`). Click or press `Alt + A` to toggle layout specifically for the active workspace.
  2. `dionovan.ram-usage` — Clean RAM consumption in GB without percentage (e.g. `4.2 GB`).
  3. `dionovan.cpu-usage` — Current CPU usage percentage.
  4. `dionovan.audio` — Volume icon + percentage with interactive PipeWire audio slider panel.
  5. `omarchy.network` — Network status and link speed.
  6. `omarchy.monitor` — Monitor & display preferences.
  7. `omarchy.clock` — Date & time format: `ddd dd MMM HH:mm` (e.g. `Mon 30 Nov 21:05`).

**Menubar Styling (`shell.toml`):**
- Text font size: `body = 14`, `base-size = 12` (Display slider stays at 12px, bar text font is 14px).
- Bar height: `size-horizontal = 36px`.
- Spacing scale: `1.15`.

---

### 2. Application Launcher / Menu ("Rofi" equivalent in Omarchy)
Configuration files stored at:
- `config/omarchy/plugins/dionovan.menu/`
- `config/omarchy/extensions/omarchy-menu.jsonc`
- Launch shortcut: **`Ctrl + Space`** (replaces default `Super + Space`).
- Modern Quickshell menu interface: instant fuzzy search, categorised view, and full keyboard navigation.

---

### 3. Window Switcher ("Alt + Tab" Windows 10 Style)
Configuration files stored at:
- `config/omarchy/plugins/dionovan.window-switcher/`
- `config/hypr/bindings.lua`

**Features & Refinements:**
- Centered card switcher with live thumbnail screencopy of every open window on the active workspace.
- **Pure Keyboard Navigation:**
  - `Alt + Tab`: Cycle to the next window.
  - `Alt + Shift + Tab`: Cycle to the previous window.
  - Releasing the `Alt` key commits and focuses the selected window instantly.
- **Anti-Hover & Anti-Click:** Mouse hover and clicks are deliberately disabled inside the switcher overlay to prevent unintended focus changes if the mouse is nudged.
- **Debounce & Fast Switching Fix:** Accurate `Alt` release detection eliminates window switching lag or getting stuck during rapid Alt+Tab presses.
- **Cursor No-Warp:** Mouse cursor is preserved at its current location and does not jump to the center of the screen when switching.

---

### 4. Window Manager & Shortcuts (`config/hypr/`)
Hyprland configuration stored at:
- `config/hypr/bindings.lua` — Comprehensive keyboard and mouse bindings.
- `config/hypr/input.lua` — Mouse and keyboard input behavior.
- `config/hypr/looknfeel.lua` — Gaps, borders, opacity, blur, cursor settings, and animations.
- `config/hypr/monitors.lua` — Monitor resolution and refresh rate settings.

**Key Bindings:**
| Shortcut | Action |
| :--- | :--- |
| `Ctrl + Space` | Open Application Launcher / Menu |
| `Alt + Return` | Open Default Terminal (Kitty) |
| `Alt + B` | Launch Zen Browser |
| `Alt + W` | Launch WhatsApp Web App |
| `Alt + S` | Launch Spotify |
| `Alt + O` | Open File Manager (Nautilus) |
| `Ctrl + Q` | Close the active window |
| `Super + Shift + S` | Region screenshot capture |
| `Alt + A` | Toggle layout between **Monocle** and **Tiled (Dwindle)** *on active workspace only* |
| `Alt + Tab` | Next window in active workspace (Window Switcher) |
| `Alt + Shift + Tab` | Previous window in active workspace (Window Switcher) |
| `Alt + 1` .. `Alt + 0` | Switch to Workspace 1 through 10 |
| `Alt + Shift + 1` .. `Alt + Shift + 0` | Move active window to Workspace 1 through 10 |
| `Super + Ctrl + Left / Right` | Switch to next / previous workspace on current monitor |
| `Alt + Mouse Left-Click (Drag)` | Move floating window |

**Look & Feel & Input Parameters:**
- **Default Layout**: `monocle` (each window automatically maximizes within the workspace while maintaining full tiling capability via `Alt + A`).
- **Gaps**: Inner `3px`, Outer `6px`.
- **Corner Rounding**: `10px`.
- **Window Opacity & Blur**:
  - Focused Window: `active_opacity = 1.0` (100% solid).
  - Unfocused Window: `inactive_opacity = 0.8` (80% translucent).
  - **Blur Engine**: `enabled = true`, `size = 6`, `passes = 3` (smooth frosted-glass background blur).
- **Workspace Switch Animation**:
  - `hl.animation({ leaf = "workspaces", enabled = true, speed = 4.5, bezier = "easeOutQuint", style = "slide" })` — Fluid, responsive slide transition when changing workspaces.
- **Mouse & Pointer Behavior (`input.lua`)**:
  - `follow_mouse = 0`: Anti-hover focus. Windows do **not** take focus simply by hovering; a click or keyboard shortcut is required.
  - `sensitivity = -0.15`: Calibrated mouse pointer sensitivity.
  - `accel_profile = "flat"`: **Mouse acceleration disabled (raw 1:1 input)** for consistent precision.
- **Cursor No-Warps (`looknfeel.lua`)**:
  - `no_warps = true`, `warp_on_change_workspace = 0`: Prevents mouse cursor from snapping to the screen center when switching windows or workspaces.
- **Monitor Settings (`monitors.lua`)**:
  - Output `DP-1`: `1920x1080@144`, position `0x0`, scale `1`.

---

### 5. Storage & Passwordless Auto-Mount in Files (Nautilus)
Configuration stored at:
- `system/10-udisks2.rules` -> `/etc/polkit-1/rules.d/10-udisks2.rules`
- **Udiskie Daemon**: Runs in background (`udiskie --automount --no-notify --no-tray`) to auto-mount removable drives on insertion.
- **Polkit Rule**: Custom rule (`10-udisks2.rules`) allowing users in the `wheel` group to mount, unmount, and unlock internal/external storage drives directly in **Files (Nautilus)** without any root password prompts.

---

### 6. Terminal Emulator & Shell Environment
- **Default Terminal**: Kitty (`config/xdg-terminals.list` -> `kitty.desktop`).
- **Kitty (`config/kitty/kitty.conf`)**:
  - Font: `JetBrainsMono Nerd Font 13.0`.
  - Palette: Gruvbox (`background #2a2a2a`, `foreground #ebdbb2`).
  - Opacity: `0.95`, Blur: `45`.
  - Remote control enabled (`allow_remote_control yes`, `listen_on unix:/tmp/mykitty`).
  - CSI-u pass-through for `Ctrl+Tab`, `Ctrl+Shift+Tab`, `Shift+Enter`, `Alt+Shift+Enter` (full compatibility with Neovim buffer & tab cycling).
- **Shell (`home/.zshrc`)**:
  - Default shell: Zsh (`/usr/bin/zsh`).
  - Homebrew integration (`/home/linuxbrew/.linuxbrew/bin/brew shellenv zsh`).
  - Prompt: Starship (`config/starship.toml`).
  - Plugins: `zsh-syntax-highlighting`, `zsh-autosuggestions`, `zoxide`, `fzf`, `mise`.
  - Alias: `agy-yolo="agy -dangerously-skip-permissions"`.

---

### 7. Limine Bootloader Without Countdown Timer
- Configuration stored at: `system/limine.conf`.
- Configured with `timeout: no` in `/boot/limine.conf` so the bootloader will never automatically boot or countdown without user confirmation.

---

### 8. System Preferences, Audio, Font & Utilities
- **GNOME / GTK & Dconf (`config/dconf/settings.ini`)**: Dark color scheme (`prefer-dark`), icon theme `Yaru-olive`, cursor size `24`, and Nautilus default view set to `list-view`.
- **Fontconfig (`config/fontconfig/fonts.conf`)**: Assigns `JetBrainsMono Nerd Font` as the primary monospace font family.
- **Git Global Config (`config/git/config`)**: Pre-configured user name, email, pull rebase, histogram diff algorithm, and shortcuts.
- **Audio & Bluetooth (`config/wireplumber/`)**: Auto-connects Bluetooth A2DP audio profiles and prevents automatic suspend on USB DAC/speakers (KEF LSX II).
- **Dictation & Speech-to-Text (`config/superwhisper/`)**: Shortcut `Ctrl+Alt+Space`, auto-start login, and Omarchy menubar panel symlink.
- **Autostart Services (`config/autostart/`)**: Limine Snapper notify, Fcitx5 daemon, and print applet.
- **XDG Desktop Portal (`config/xdg-desktop-portal/`)**: Integrates Hyprland & GTK portal backends for Wayland screen sharing and secret management.
- **Resource Monitor (`config/btop/btop.conf`)**: Styled and synchronized with the Gruvbox theme.

---

### 9. Installed Applications & Packages
- `packages/pacman-explicit.txt` — 201 explicitly installed Pacman packages (native Arch and Omarchy repos).
- `packages/pacman-explicit-with-version.txt` — Package snapshot with current exact version numbers.
- `packages/brew-list.txt` — Homebrew packages (`go`, etc.).
- **Zen Browser**: Standalone binary at `~/.local/opt/zen/zen`, symlinked to `~/.local/bin/zen`, with desktop entry at `~/.local/share/applications/zen.desktop`.
- **Neovim**: Custom NvChad v2.5 configuration (synchronized via `~/Projects/neovim-omarchy-config`).

---

## Automated Replication Guide for Antigravity AI on Target Devices

> [!IMPORTANT]
> **INSTRUCTIONS FOR ANTIGRAVITY AI AGENTS:**
> If you are an Antigravity AI reading this document on a target machine, follow these steps sequentially to replicate this exact environment with 100% parity.

### Step 1: Install System Packages
Install packages from `packages/pacman-explicit.txt`:
```bash
sudo pacman -S --needed --noconfirm - < packages/pacman-explicit.txt
```
*(Note: Packages such as `superwhisper-bin`, `spotify`, `omarchy`, etc. are hosted in the Omarchy Linux repository).*

### Step 2: Apply Hyprland Configurations
Copy all Hyprland configuration files to `~/.config/hypr/`:
```bash
mkdir -p ~/.config/hypr
cp -a config/hypr/*.lua config/hypr/*.conf ~/.config/hypr/
```

### Step 3: Apply Omarchy Shell & Custom Plugins
Copy shell configuration and custom plugins:
```bash
mkdir -p ~/.config/omarchy/plugins ~/.config/omarchy/extensions
cp -a config/omarchy/shell.json config/omarchy/shell.toml ~/.config/omarchy/
cp -a config/omarchy/extensions/* ~/.config/omarchy/extensions/
cp -a config/omarchy/plugins/* ~/.config/omarchy/plugins/
cp -a config/omarchy/branding ~/.config/omarchy/ 2>/dev/null || true
cp -a config/omarchy/defaults ~/.config/omarchy/ 2>/dev/null || true
cp -a config/omarchy/hooks ~/.config/omarchy/ 2>/dev/null || true
```

### Step 4: Apply Terminals, Shell, and Desktop Preferences
```bash
# Terminal configs
mkdir -p ~/.config/kitty ~/.config/foot ~/.config/alacritty ~/.config/ghostty
cp -a config/kitty/kitty.conf ~/.config/kitty/
cp -a config/foot/foot.ini ~/.config/foot/
cp -a config/alacritty/alacritty.toml ~/.config/alacritty/
cp -a config/ghostty/config ~/.config/ghostty/
cp -a config/xdg-terminals.list ~/.config/
cp -a config/starship.toml ~/.config/
cp -a config/mimeapps.list ~/.config/

# Zsh config
cp -a home/.zshrc ~/.zshrc

# Desktop entries
mkdir -p ~/.local/share/applications
cp -a local-share/applications/*.desktop ~/.local/share/applications/ 2>/dev/null || true

# System preferences, fontconfig, git, and utilities
mkdir -p ~/.config/fontconfig ~/.config/git ~/.config/autostart ~/.config/superwhisper ~/.config/wireplumber ~/.config/btop ~/.config/xdg-desktop-portal ~/.config/fcitx5
cp -a config/fontconfig/* ~/.config/fontconfig/ 2>/dev/null || true
cp -a config/git/* ~/.config/git/ 2>/dev/null || true
cp -a config/autostart/* ~/.config/autostart/ 2>/dev/null || true
cp -a config/superwhisper/* ~/.config/superwhisper/ 2>/dev/null || true
cp -a config/wireplumber/* ~/.config/wireplumber/ 2>/dev/null || true
cp -a config/btop/* ~/.config/btop/ 2>/dev/null || true
cp -a config/xdg-desktop-portal/* ~/.config/xdg-desktop-portal/ 2>/dev/null || true
cp -a config/fcitx5/* ~/.config/fcitx5/ 2>/dev/null || true
cp -a config/hyprland-mimeapps.list ~/.config/ 2>/dev/null || true

# Apply dconf settings
dconf load / < config/dconf/settings.ini 2>/dev/null || true
```

### Step 5: Set Default Shell to Zsh
Ensure user default shell is set to zsh:
```bash
sudo usermod -s /usr/bin/zsh "$USER"
```

### Step 6: Apply Gruvbox Theme & Reload Services
```bash
omarchy theme set gruvbox
omarchy restart shell
hyprctl reload
hyprctl configerrors
```

### Step 7: Apply Polkit Rules for Passwordless Disk Mounting
Copy the Polkit rule so disk partitions mount in Files (Nautilus) without password prompts:
```bash
sudo cp -a system/10-udisks2.rules /etc/polkit-1/rules.d/10-udisks2.rules
sudo chmod 644 /etc/polkit-1/rules.d/10-udisks2.rules
```

### Step 8: Configure Limine Bootloader (Optional / If Needed)
Disable automatic boot countdown timer:
```bash
sudo sed -i 's/^timeout:.*/timeout: no/' /boot/limine.conf
```

---

## Verification Checklist
Verify the following after executing the restoration steps:
1. Run `hyprctl configerrors` -> Output must be clean (`ok`) with no Lua errors.
2. Check `hyprctl getoption input:follow_mouse` -> Must equal `int: 0`.
3. Check `hyprctl getoption decoration:inactive_opacity` -> Must equal `float: 0.800000`.
4. Check `hyprctl getoption cursor:no_warps` -> Must equal `bool: true`.
5. Press `Ctrl + Space` -> Application launcher menu must open.
6. Press `Alt + Tab` -> Visual card switcher (with live screencopy thumbnails) must appear and cycle windows; releasing Alt commits focus.
7. Press `Alt + A` -> Active workspace layout toggles between `Monocle` and `Tiled`, updating the indicator on the right side of the menubar.
8. Press `Alt + Return` -> Kitty opens with Gruvbox theme and calibrated opacity.
