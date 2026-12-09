### 1. Packages
```bash
sudo pacman -S --needed gnome-keyring libsecret seahorse
```

### 2. PAM (SDDM already has this on Arch, but verify)
```bash
grep -n gnome_keyring /etc/pam.d/sddm
```
You should see lines similar to:
```
auth       optional     pam_gnome_keyring.so
session    optional     pam_gnome_keyring.so auto_start
```
If missing, add them (auth line at the end of the auth section, session line at the end of the session section).

### 3. Enable the systemd user service (the modern default)
```bash
systemctl --user enable --now gnome-keyring-daemon.socket gnome-keyring-daemon.service
```

### 4. Hyprland Lua (environment hand-off only)
In `~/.config/hypr/hyprland.lua` (or a file you require):
```lua
hl.on("hyprland.start", function()
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
  hl.exec_cmd("dbus-update-activation-environment --systemd --all")
end)
```
Do **not** start `gnome-keyring-daemon` manually here — the systemd service already does it.

### 5. Keyring password must match your account password
- Open Seahorse (`seahorse`).
- You will usually have `Login` and `Default`.
- Right-click each → Change Password → set both to **exactly** your user account password (the one you type at SDDM).
- Make sure `Login` is set as the default keyring (or leave `Default` as default if you prefer — both must have the matching password).
- Zed and Chromium Safe Storage typically live in `Default`; matching the password is what makes them unlock automatically.

### 6. Optional: XDG portal preference
```bash
mkdir -p ~/.config/xdg-desktop-portal
```
Create `~/.config/xdg-desktop-portal/hyprland-portals.conf` (adjust the desktop name if `echo $XDG_CURRENT_DESKTOP` shows something else):
```ini
[preferred]
default=hyprland;gtk
org.freedesktop.impl.portal.Secret=gnome-keyring
```

### 7. Apply
Log out completely and log back in through SDDM.

### 8. Verify
```bash
busctl --user status org.freedesktop.secrets
systemctl --user status gnome-keyring-daemon
```
The secrets name should be owned by `gnome-keyring-daemon` and the service active. Then open Zed — it should no longer prompt and should remember the Grok login.

That’s the full working setup. Save this and you can reproduce it on a fresh install.
