# Omarchy Linux Full System Configuration & Dotfiles

> **Author**: Dionovan  
> **Target OS**: Omarchy Linux (Arch Linux + Hyprland)  
> **Theme**: Gruvbox (`#282828` dark aesthetic with `#d4be98` foreground and `#7daea3` accent)  
> **Default Shell**: Zsh (`/usr/bin/zsh`)  
> **Default Terminal**: Kitty (`JetBrainsMono Nerd Font 13.0`, opacity `0.95`, blur `45`, CSI-u pass-through)

Repository ini berisi **seluruh konfigurasi sistem Omarchy** yang telah dikustomisasi secara menyeluruh: top bar / menubar (Quickshell), window switcher (`Alt + Tab`), application launcher / menu, shortcuts keyboard & mouse, konfigurasi terminal emulator, shell environment, bootloader Limine, serta daftar seluruh paket aplikasi yang terinstall.

---

## Ringkasan Konfigurasi Sistem

### 1. Menubar / Top Bar (Quickshell Shell)
Konfigurasi tersimpan di:
- `config/omarchy/shell.json`
- `config/omarchy/shell.toml`
- `config/omarchy/plugins/`

**Tata Letak Bar:**
- **Sisi Kiri:**
  1. `dionovan.menu` — Tombol launcher menu dengan ikon logo Arch Linux yang kontras dan bersih.
  2. `omarchy.workspaces` — Indikator workspace aktif.
  3. `dionovan.open-apps` — Menampilkan nama aplikasi dari window yang sedang aktif/difokuskan saja (tanpa ikon).
- **Sisi Kanan:**
  1. `dionovan.active-layout` — Menampilkan layout workspace yang sedang aktif (`󰖯 Monocle` atau `󰙀 Tiled`). Klik atau tekan `Alt + A` untuk toggle layout khusus workspace tersebut.
  2. `dionovan.ram-usage` — Penggunaan RAM dalam format GB murni (misal `4.2 GB`, tanpa persentase).
  3. `dionovan.cpu-usage` — Persentase penggunaan CPU saat ini.
  4. `dionovan.audio` — Ikon volume + persentase audio aktif dengan panel slider PipeWire.
  5. `omarchy.network` — Status dan kecepatan jaringan.
  6. `omarchy.monitor` — Pengaturan monitor & display.
  7. `omarchy.clock` — Format jam dan tanggal: `ddd dd MMM HH:mm` (contoh: `Sen 30 Nov 21:05`).

**Styling Menubar (`shell.toml`):**
- Ukuran font teks menubar: `body = 14`, `base-size = 12` (slider Display tetap di 12px, namun font teks bar 14px).
- Tinggi bar: `size-horizontal = 36px`.
- Spacing scale: `1.15`.

---

### 2. Application Launcher / Menu ("Rofi" di Omarchy)
Konfigurasi tersimpan di:
- `config/omarchy/plugins/dionovan.menu/`
- `config/omarchy/extensions/omarchy-menu.jsonc`
- Shortcut pembuka: **`Ctrl + Space`** (menggantikan default `Super + Space`).
- Tampilan menu Quickshell yang modern, cepat, searchable, dan mendukung navigasi keyboard penuh.

---

### 3. Window Switcher ("Alt + Tab" Windows 10 Style)
Konfigurasi tersimpan di:
- `config/omarchy/plugins/dionovan.window-switcher/`
- `config/hypr/bindings.lua`

**Fitur & Perbaikan:**
- Menampilkan card switcher di tengah layar dengan live thumbnail screencopy setiap window yang terbuka di workspace aktif.
- **Navigasi Keyboard Murni:**
  - `Alt + Tab`: Pindah ke window berikutnya.
  - `Alt + Shift + Tab`: Pindah ke window sebelumnya.
  - Melepas tombol `Alt` langsung mengaktifkan (commit) window yang dipilih.
- **Anti-Hover & Anti-Click Mouse:** Mouse hover dan mouse click sengaja dinonaktifkan di dalam Alt+Tab agar window tidak berpindah secara tidak sengaja saat mouse tersenggol.
- **Debounce & Fast Switching Fix:** Pelepasan modifier `Alt` ditangkap secara akurat sehingga Alt+Tab cepat tidak akan tersangkut.
- **Cursor No-Warp:** Posisi kursor mouse tidak dipaksa melompat ke tengah layar saat berpindah window.

---

### 4. Window Manager & Shortcuts (`config/hypr/`)
Konfigurasi Hyprland tersimpan di:
- `config/hypr/bindings.lua` — Daftar shortcut keyboard & mouse lengkap.
- `config/hypr/input.lua` — Pengaturan input mouse & keyboard.
- `config/hypr/looknfeel.lua` — Gaps, borders, opacity, blur, cursor behavior.
- `config/hypr/monitors.lua` — Konfigurasi monitor & refresh rate.

**Daftar Shortcut Utama:**
| Shortcut | Aksi |
| :--- | :--- |
| `Ctrl + Space` | Buka Menu / App Launcher |
| `Alt + Return` | Buka Terminal Default (Kitty) |
| `Alt + B` | Buka Zen Browser |
| `Alt + W` | Buka WhatsApp Web App |
| `Alt + S` | Buka Spotify |
| `Alt + O` | Buka File Manager (Nautilus) |
| `Ctrl + Q` | Tutup window yang aktif |
| `Super + Shift + S` | Screenshot layar / region capture |
| `Alt + A` | Toggle layout **Monocle** / **Tiled (Dwindle)** *hanya pada workspace aktif* |
| `Alt + Tab` | Next window di workspace aktif (Window Switcher) |
| `Alt + Shift + Tab` | Previous window di workspace aktif (Window Switcher) |
| `Alt + 1` .. `Alt + 0` | Pindah ke Workspace 1 s/d 10 |
| `Alt + Shift + 1` .. `Alt + Shift + 0` | Pindahkan window aktif ke Workspace 1 s/d 10 |
| `Super + Ctrl + Left / Right` | Pindah ke workspace berikutnya / sebelumnya di monitor aktif |
| `Alt + Mouse Left-Click (Drag)` | Pindahkan posisi floating window |

**Pengaturan Look & Feel & Input:**
- **Layout Bawaan**: `monocle` (tiap window otomatis memenuhi workspace namun tetap mendukung tiling saat diubah via `Alt + A`).
- **Gaps**: Inner `3px`, Outer `6px`.
- **Corner Rounding**: `10px`.
- **Window Opacity & Blur**:
  - Window Aktif: `active_opacity = 1.0` (100% solid).
  - Window Tidak Aktif: `inactive_opacity = 0.8` (80% transparan).
  - **Efek Blur**: `enabled = true`, `size = 6`, `passes = 3` (window tidak aktif akan tembus pandang dengan efek frosted glass / blur halus).
- **Animasi Perpindahan Workspace**:
  - `hl.animation({ leaf = "workspaces", enabled = true, speed = 4.5, bezier = "easeOutQuint", style = "slide" })` — Animasi geser (slide) yang mulus dan responsif saat berpindah workspace.
- **Mouse & Input Behavior (`input.lua`)**:
  - `follow_mouse = 0`: Window **tidak akan aktif hanya karena di-hover mouse**. Window baru aktif jika diklik atau dipindah via keyboard.
  - `sensitivity = -0.15`: Pengaturan sensitivitas mouse yang disesuaikan.
  - `accel_profile = "flat"`: **Mouse acceleration dinonaktifkan (raw input)** untuk pergerakan kursor yang konsisten dan akurat.
- **Cursor No-Warps (`looknfeel.lua`)**:
  - `no_warps = true`, `warp_on_change_workspace = 0`: Kursor mouse tidak bergerak / melompat ke tengah layar saat ganti window atau workspace.
- **Monitor (`monitors.lua`)**:
  - Output `DP-1`: `1920x1080@144`, position `0x0`, scale `1`.

---

### 5. Auto Mount Storage / Disk di Files (Nautilus)
Konfigurasi tersimpan di:
- `system/10-udisks2.rules` -> `/etc/polkit-1/rules.d/10-udisks2.rules`
- **Udiskie Daemon**: Berjalan di background (`udiskie --automount --no-notify --no-tray`) untuk mendeteksi storage eksternal (USB / HDD / SSD eksternal) dan otomatis melakukan mount.
- **Polkit Rule Passwordless Mount**: Aturan Polkit khusus (`10-udisks2.rules`) yang memberikan izin kepada user di grup `wheel` untuk melakukan mount, unmount, dan unlock partisi disk internal/eksternal secara langsung di aplikasi **Files (Nautilus)** tanpa memunculkan pop-up permintaan password root.

---

### 6. Terminal Emulator & Shell
- **Default Terminal**: Kitty (`config/xdg-terminals.list` -> `kitty.desktop`).
- **Kitty (`config/kitty/kitty.conf`)**:
  - Font: `JetBrainsMono Nerd Font 13.0`.
  - Warna: Gruvbox (`background #2a2a2a`, `foreground #ebdbb2`).
  - Opacity: `0.95`, Blur: `45`.
  - Remote control enabled (`allow_remote_control yes`, `listen_on unix:/tmp/mykitty`).
  - CSI-u pass-through untuk `Ctrl+Tab`, `Ctrl+Shift+Tab`, `Shift+Enter`, `Alt+Shift+Enter` (kompatibel penuh dengan Neovim buffer & tab cycling).
- **Shell (`home/.zshrc`)**:
  - Default shell: Zsh (`/usr/bin/zsh`).
  - Integrasi Homebrew (`/home/linuxbrew/.linuxbrew/bin/brew shellenv zsh`).
  - Prompt: Starship (`config/starship.toml`).
  - Plugins: `zsh-syntax-highlighting`, `zsh-autosuggestions`, `zoxide`, `fzf`, `mise`.
  - Alias: `agy-yolo="agy -dangerously-skip-permissions"`.

---

### 7. Bootloader Limine Tanpa Timer
- Konfigurasi tersimpan di: `system/limine.conf`.
- Mengatur `timeout: no` pada `/boot/limine.conf` agar bootloader tidak menghitung mundur (countdown) beberapa detik dan tidak otomatis boot ke OS tanpa konfirmasi manual user.

---

### 8. System Preferences, Audio, Font & Utilities
- **GNOME / GTK & Dconf (`config/dconf/settings.ini`)**: Dark color scheme (`prefer-dark`), icon theme `Yaru-olive`, cursor size `24`, dan Nautilus file manager `default-folder-viewer='list-view'`.
- **Fontconfig (`config/fontconfig/fonts.conf`)**: Menetapkan `JetBrainsMono Nerd Font` sebagai prioritas pertama font monospace sistem.
- **Git Global Config (`config/git/config`)**: Konfigurasi nama, email, pull rebase, histogram diff, dan git shortcuts.
- **Audio & Bluetooth (`config/wireplumber/`)**: Auto-connect Bluetooth A2DP audio profiles dan pencegahan suspend otomatis pada DAC/Speaker USB (KEF LSX II).
- **Dictation & Speech-to-Text (`config/superwhisper/`)**: Shortcut dictation `Ctrl+Alt+Space`, auto-start login, dan symlink plugin menubar Omarchy.
- **Autostart Services (`config/autostart/`)**: Limine Snapper notify, Fcitx5 daemon, dan print applet.
- **XDG Desktop Portal (`config/xdg-desktop-portal/`)**: Integrasi backend Hyprland & GTK portal untuk Wayland screen sharing.
- **Resource Monitor (`config/btop/btop.conf`)**: Tampilan btop tersinkron dengan tema sistem Gruvbox.

---

### 9. Daftar Aplikasi & Paket Terpasang
- `packages/pacman-explicit.txt` — Daftar 201 paket eksplisit pacman (arch native & omarchy repository).
- `packages/pacman-explicit-with-version.txt` — Paket lengkap beserta nomor versi saat ini.
- `packages/brew-list.txt` — Paket Homebrew (`go`, dll.).
- **Zen Browser**: Standalone binary di `~/.local/opt/zen/zen`, symlink di `~/.local/bin/zen`, dan desktop entry di `~/.local/share/applications/zen.desktop`.
- **Neovim**: Custom NvChad v2.5 configuration (tersinkron di repo `~/Projects/neovim-omarchy-config`).

---

## Panduan Otomatis untuk Antigravity AI di Device Lain

> [!IMPORTANT]
> **PETUNJUK KHUSUS UNTUK AGENT / AI ANTIGRAVITY:**
> Jika kamu adalah AI Antigravity yang membaca dokumen ini di perangkat baru / target, ikuti langkah-langkah di bawah ini secara presisi dan berurutan untuk menerapkan seluruh konfigurasi sistem ini agar 100% identik dengan mesin sumber.

### Step 1: Install Paket Sistem Arch Linux
Jalankan instalasi paket dari file `packages/pacman-explicit.txt`:
```bash
sudo pacman -S --needed --noconfirm - < packages/pacman-explicit.txt
```
*(Catatan: Paket seperti `superwhisper-bin`, `spotify`, `omarchy`, dll. tersedia di repositori bawaan Omarchy Linux).*

### Step 2: Terapkan Konfigurasi Hyprland
Salin seluruh file konfigurasi Hyprland ke `~/.config/hypr/`:
```bash
mkdir -p ~/.config/hypr
cp -a config/hypr/*.lua config/hypr/*.conf ~/.config/hypr/
```

### Step 3: Terapkan Konfigurasi Omarchy Shell & Custom Plugins
Salin file konfigurasi shell dan custom plugins:
```bash
mkdir -p ~/.config/omarchy/plugins ~/.config/omarchy/extensions
cp -a config/omarchy/shell.json config/omarchy/shell.toml ~/.config/omarchy/
cp -a config/omarchy/extensions/* ~/.config/omarchy/extensions/
cp -a config/omarchy/plugins/* ~/.config/omarchy/plugins/
cp -a config/omarchy/branding ~/.config/omarchy/ 2>/dev/null || true
cp -a config/omarchy/defaults ~/.config/omarchy/ 2>/dev/null || true
cp -a config/omarchy/hooks ~/.config/omarchy/ 2>/dev/null || true
```

### Step 4: Terapkan Konfigurasi Terminal, Shell, dan Launcher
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

### Step 5: Atur Default Shell ke Zsh
Pastikan shell pengguna saat ini adalah zsh:
```bash
sudo usermod -s /usr/bin/zsh "$USER"
```

### Step 6: Terapkan Tema Gruvbox & Reload Layanan
```bash
omarchy theme set gruvbox
omarchy restart shell
hyprctl reload
hyprctl configerrors
```

### Step 7: Pasang Aturan Polkit Auto Mount Disk di Files
Salin aturan Polkit agar klik storage / disk di Files (Nautilus) tidak meminta password:
```bash
sudo cp -a system/10-udisks2.rules /etc/polkit-1/rules.d/10-udisks2.rules
sudo chmod 644 /etc/polkit-1/rules.d/10-udisks2.rules
```

### Step 8: Atur Bootloader Limine (Opsional / Jika Diperlukan)
Untuk mematikan timer otomatis boot:
```bash
sudo sed -i 's/^timeout:.*/timeout: no/' /boot/limine.conf
```

---

## Verifikasi Checklist untuk AI / User
Setelah menjalankan langkah-langkah di atas, lakukan verifikasi berikut:
1. Jalankan `hyprctl configerrors` -> Output harus bersih (`ok`) tanpa error Lua.
2. Cek `hyprctl getoption input:follow_mouse` -> Nilai harus `int: 0`.
3. Cek `hyprctl getoption decoration:inactive_opacity` -> Nilai harus `float: 0.800000`.
4. Cek `hyprctl getoption cursor:no_warps` -> Nilai harus `bool: true`.
5. Tekan `Ctrl + Space` -> Menu launcher harus terbuka.
6. Tekan `Alt + Tab` -> Window switcher visual (live screencopy preview) harus muncul dan memilih window berikutnya saat ditekan berulang, lalu commit saat tombol Alt dilepas.
7. Tekan `Alt + A` -> Layout workspace aktif harus berganti antara `Monocle` dan `Tiled`, dan keterangan di menubar kanan harus ikut ter-update.
8. Tekan `Alt + Return` -> Kitty terminal harus terbuka dengan warna Gruvbox dan transparansi yang menyatu.
