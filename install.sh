#!/usr/bin/env bash
# ==============================================================================
# Omarchy Linux System Configuration & Dotfiles Restore Script
# Repository: ~/Projects/omarchy-system-config
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_SUFFIX="$(date +%Y%m%d_%H%M%S)"

info() {
  echo -e "\e[34m[INFO]\e[0m $*"
}

success() {
  echo -e "\e[32m[SUCCESS]\e[0m $*"
}

warn() {
  echo -e "\e[33m[WARN]\e[0m $*"
}

error() {
  echo -e "\e[31m[ERROR]\e[0m $*" >&2
}

backup_if_exists() {
  local target="$1"
  if [[ -e "$target" ]]; then
    local backup="${target}.backup_${BACKUP_SUFFIX}"
    info "Backing up existing $(basename "$target") -> $(basename "$backup")"
    cp -a "$target" "$backup"
  fi
}

install_packages() {
  info "Installing system packages via pacman..."
  local pkg_file="${SCRIPT_DIR}/packages/pacman-explicit.txt"
  if [[ -f "$pkg_file" ]]; then
    if command -v pacman &>/dev/null; then
      sudo pacman -S --needed --noconfirm - < "$pkg_file" || {
        warn "Some packages failed to install in batch, trying with fallback..."
        grep -vE '^\s*#' "$pkg_file" | xargs -r -n 1 sudo pacman -S --needed --noconfirm || true
      }
      success "Packages installation completed."
    else
      warn "pacman not found, skipping pacman packages installation."
    fi
  fi
}

install_configs() {
  info "Applying Hyprland configurations..."
  mkdir -p "${HOME}/.config/hypr"
  backup_if_exists "${HOME}/.config/hypr/bindings.lua"
  backup_if_exists "${HOME}/.config/hypr/looknfeel.lua"
  backup_if_exists "${HOME}/.config/hypr/input.lua"
  backup_if_exists "${HOME}/.config/hypr/monitors.lua"
  cp -a "${SCRIPT_DIR}/config/hypr/"* "${HOME}/.config/hypr/"
  success "Hyprland configs restored."

  info "Applying Omarchy top bar, shell, and custom plugins..."
  mkdir -p "${HOME}/.config/omarchy/plugins"
  mkdir -p "${HOME}/.config/omarchy/extensions"
  backup_if_exists "${HOME}/.config/omarchy/shell.json"
  backup_if_exists "${HOME}/.config/omarchy/shell.toml"
  cp -a "${SCRIPT_DIR}/config/omarchy/shell.json" "${HOME}/.config/omarchy/"
  cp -a "${SCRIPT_DIR}/config/omarchy/shell.toml" "${HOME}/.config/omarchy/"
  cp -a "${SCRIPT_DIR}/config/omarchy/extensions/"* "${HOME}/.config/omarchy/extensions/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/omarchy/branding" "${HOME}/.config/omarchy/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/omarchy/defaults" "${HOME}/.config/omarchy/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/omarchy/hooks" "${HOME}/.config/omarchy/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/omarchy/plugins/"* "${HOME}/.config/omarchy/plugins/"
  success "Omarchy shell & plugins restored."

  info "Applying Terminal configurations (Kitty, Foot, Alacritty, Ghostty)..."
  mkdir -p "${HOME}/.config/kitty" "${HOME}/.config/foot" "${HOME}/.config/alacritty" "${HOME}/.config/ghostty"
  backup_if_exists "${HOME}/.config/kitty/kitty.conf"
  backup_if_exists "${HOME}/.config/foot/foot.ini"
  backup_if_exists "${HOME}/.config/alacritty/alacritty.toml"
  backup_if_exists "${HOME}/.config/ghostty/config"
  cp -a "${SCRIPT_DIR}/config/kitty/kitty.conf" "${HOME}/.config/kitty/"
  cp -a "${SCRIPT_DIR}/config/foot/foot.ini" "${HOME}/.config/foot/"
  cp -a "${SCRIPT_DIR}/config/alacritty/alacritty.toml" "${HOME}/.config/alacritty/"
  cp -a "${SCRIPT_DIR}/config/ghostty/config" "${HOME}/.config/ghostty/"
  cp -a "${SCRIPT_DIR}/config/xdg-terminals.list" "${HOME}/.config/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/starship.toml" "${HOME}/.config/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/mimeapps.list" "${HOME}/.config/" 2>/dev/null || true
  success "Terminal configurations restored."

  info "Applying Shell config (~/.zshrc)..."
  backup_if_exists "${HOME}/.zshrc"
  cp -a "${SCRIPT_DIR}/home/.zshrc" "${HOME}/.zshrc"
  success "~/.zshrc restored."

  info "Applying custom desktop entries..."
  mkdir -p "${HOME}/.local/share/applications"
  cp -a "${SCRIPT_DIR}/local-share/applications/"*.desktop "${HOME}/.local/share/applications/" 2>/dev/null || true
  success "Desktop entries restored."

  info "Applying system utilities, fontconfig, git, and media configs..."
  mkdir -p "${HOME}/.config/fontconfig" "${HOME}/.config/git" "${HOME}/.config/autostart"
  mkdir -p "${HOME}/.config/superwhisper" "${HOME}/.config/wireplumber" "${HOME}/.config/btop"
  mkdir -p "${HOME}/.config/xdg-desktop-portal" "${HOME}/.config/fcitx5"

  cp -a "${SCRIPT_DIR}/config/fontconfig/"* "${HOME}/.config/fontconfig/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/git/"* "${HOME}/.config/git/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/autostart/"* "${HOME}/.config/autostart/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/superwhisper/"* "${HOME}/.config/superwhisper/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/wireplumber/"* "${HOME}/.config/wireplumber/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/btop/"* "${HOME}/.config/btop/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/xdg-desktop-portal/"* "${HOME}/.config/xdg-desktop-portal/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/fcitx5/"* "${HOME}/.config/fcitx5/" 2>/dev/null || true
  cp -a "${SCRIPT_DIR}/config/hyprland-mimeapps.list" "${HOME}/.config/" 2>/dev/null || true

  # Link superwhisper omarchy plugin if superwhisper is installed
  if [[ -d "/opt/superwhisper/assets/omarchy-plugin/superwhisper-panel" ]]; then
    ln -sf /opt/superwhisper/assets/omarchy-plugin/superwhisper-panel "${HOME}/.config/omarchy/plugins/superwhisper-panel"
  fi

  # Apply dconf settings (GNOME & GTK themes, icons, nautilus layout)
  if command -v dconf &>/dev/null && [[ -f "${SCRIPT_DIR}/config/dconf/settings.ini" ]]; then
    info "Applying dconf preferences (theme, icons, nautilus)..."
    dconf load / < "${SCRIPT_DIR}/config/dconf/settings.ini" || true
  fi
  success "All environment and application configs restored."
}

setup_theme_and_services() {
  info "Applying Gruvbox theme..."
  if command -v omarchy &>/dev/null; then
    omarchy theme set gruvbox 2>/dev/null || true
    omarchy restart shell 2>/dev/null || true
  fi

  info "Reloading Hyprland configuration..."
  if command -v hyprctl &>/dev/null; then
    hyprctl reload || true
    hyprctl configerrors || true
  fi

  info "Setting default shell to Zsh..."
  if [[ "${SHELL}" != *"zsh"* ]] && command -v zsh &>/dev/null; then
    sudo usermod -s "$(which zsh)" "${USER}" 2>/dev/null || chsh -s "$(which zsh)" || true
  fi
}

setup_system_rules() {
  if [[ -f "${SCRIPT_DIR}/system/10-udisks2.rules" ]]; then
    info "Applying Polkit rules for passwordless disk mounting (udisks2) in Files..."
    if [[ -d "/etc/polkit-1/rules.d" ]]; then
      sudo cp -a "${SCRIPT_DIR}/system/10-udisks2.rules" /etc/polkit-1/rules.d/10-udisks2.rules 2>/dev/null || {
        warn "Could not copy /etc/polkit-1/rules.d/10-udisks2.rules with sudo directly, trying pkexec..."
        pkexec cp -a "${SCRIPT_DIR}/system/10-udisks2.rules" /etc/polkit-1/rules.d/10-udisks2.rules || true
      }
      sudo chmod 644 /etc/polkit-1/rules.d/10-udisks2.rules 2>/dev/null || true
      success "Polkit udisks2 rule applied."
    fi
  fi
}

setup_bootloader() {
  if [[ -f "/boot/limine.conf" && -f "${SCRIPT_DIR}/system/limine.conf" ]]; then
    read -rp "Do you want to apply Limine bootloader timer disabled (timeout: no)? [y/N]: " apply_boot
    if [[ "${apply_boot,,}" == "y" ]]; then
      info "Applying /boot/limine.conf timeout: no..."
      sudo cp -a /boot/limine.conf "/boot/limine.conf.backup_${BACKUP_SUFFIX}" || true
      sudo sed -i 's/^timeout:.*/timeout: no/' /boot/limine.conf || true
      success "Bootloader timeout updated to 'no'."
    fi
  fi
}

main() {
  local mode="${1:-all}"
  case "$mode" in
    --packages-only)
      install_packages
      ;;
    --config-only)
      install_configs
      setup_theme_and_services
      ;;
    --all|all)
      info "Starting full system restoration..."
      install_packages
      install_configs
      setup_theme_and_services
      setup_system_rules
      setup_bootloader
      success "All configurations and packages have been successfully restored!"
      ;;
    *)
      echo "Usage: $0 [--all | --config-only | --packages-only]"
      exit 1
      ;;
  esac
}

main "$@"
