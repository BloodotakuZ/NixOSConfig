#!/usr/bin/env bash
# fix‑hypr‑dots‑full.sh — fix all Hyprland‑Dots scripts for NixOS

SCRIPTS_DIR="$HOME/.config/hypr/scripts"
USERSCRIPTS_DIR="$HOME/.config/hypr/UserScripts"
BACKUP_DIR="$HOME/.config/hypr/scripts_backup_$(date +%s)"

echo "🔄 Backing up system scripts to: $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"
cp -r "$SCRIPTS_DIR"/* "$BACKUP_DIR"

echo "🔄 Also backing up user scripts"
mkdir -p "$BACKUP_DIR/UserScripts"
cp -r "$USERSCRIPTS_DIR"/* "$BACKUP_DIR/UserScripts/"

# Patch system scripts
for script in "$SCRIPTS_DIR"/*.sh; do
  echo "🔧 Patching $script"
  sed -i '1s|^.*|#!/usr/bin/env bash|' "$script"
  chmod +x "$script" 2>/dev/null || echo "⚠️ chmod +x failed for $script — check filesystem."
done

# Patch user scripts
for script in "$USERSCRIPTS_DIR"/*.sh; do
  echo "🔧 Patching user script $script"
  sed -i '1s|^.*|#!/usr/bin/env bash|' "$script"
  chmod +x "$script" 2>/dev/null || echo "⚠️ chmod +x failed for $script — check filesystem."
done

echo -e "\n✅ All scripts patched and backed up.\nYou can now run wallpaper selection with:"
echo "  sh \$HOME/.config/hypr/UserScripts/WallpaperSelect.sh"
