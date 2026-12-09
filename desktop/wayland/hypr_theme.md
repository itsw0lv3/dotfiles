Arch Linux + Hyprland — Desktop Configuration Notes

Last updated: 5 December 2026

1. System overview
OS: Arch Linux
Compositor: Hyprland
Display manager: SDDM
GTK and Qt applications are both used.
Theme preference: Catppuccin Macchiato (Blue variant for GTK/Kvantum).
2. GNOME Keyring

Installed packages:

gnome-keyring
libsecret
seahorse

SDDM PAM configuration (/etc/pam.d/sddm) already contains:

pam
-auth       optional    pam_gnome_keyring.so
-password   optional    pam_gnome_keyring.so use_authtok
-session    optional    pam_gnome_keyring.so auto_start


These entries are already present. Do not add duplicates.

The systemd user service exists:

text
gnome-keyring-daemon.service
Loaded: loaded
Active: inactive (dead)
TriggeredBy: gnome-keyring-daemon.socket


This may be normal socket activation behaviour.

Preferred architecture:

SDDM/PAM handles authentication and keyring unlocking.
D-Bus/systemd handles daemon activation.
Avoid manually starting another daemon through Hyprland unless necessary.

Still to investigate:

systemctl --user status gnome-keyring-daemon.socket
systemctl --user list-sockets | grep keyring
D-Bus activation files.
Whether the Login keyring unlocks automatically.
3. Catppuccin theme packages

Three archives were downloaded.

GTK theme

Archive:

Catppuccin-BL-LB-dark-Macchiato.tar.xz

Extracted theme directory:

Catppuccin-BL-LB-Dark-Macchiato

Installation location:

text
~/.local/share/themes/


Contains GTK theme assets.

Plasma Global Theme

Archive:

Catppuccin.Macchiato.tar.xz

Contains:

text
Catppuccin.Macchiato/
├── contents/
└── metadata.json


Correct location:

text
~/.local/share/plasma/look-and-feel/

Plasma Color Scheme

Archive:

CatppuccinMacchiato.tar.xz

Contains:

CatppuccinMacchiato.colors

Correct location:

text
~/.local/share/color-schemes/


Note: Plasma themes and color schemes are separate from Kvantum themes.

4. Kvantum / Qt theming

Kvantum is installed.

bash
sudo pacman -S kvantum


Current directory structure:

text
~/.config/Kvantum/
├── kvantum.kvconfig
└── catppuccin-macchiato-blue/
    ├── catppuccin-macchiato-blue.kvconfig
    └── catppuccin-macchiato-blue.svg


The Kvantum theme is Catppuccin Macchiato Blue.

Kvantum Manager:

bash
kvantummanager


Select catppuccin-macchiato-blue and click Use this theme.

Qt widget styling should use Kvantum.

5. Current Qt environment configuration

Previously observed:

text
QT_QPA_PLATFORMTHEME=qt6ct
QT_STYLE_OVERRIDE=kvantum


The following line was found in:

~/.config/hypr/hyprland.lua

lua
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")


We decided to remove/comment out that line to investigate potential conflicts.

Keep:

lua
hl.env("QT_STYLE_OVERRIDE", "kvantum")


Important: The qt6ct platform integration and Kvantum widget styling can coexist, but qt6ct may apply separate color, font and icon settings. Removing it is a diagnostic step, not a guaranteed fix.

After changing the environment, restart the Hyprland session.

Check:

bash
env | grep '^QT_'


Expected:

text
QT_STYLE_OVERRIDE=kvantum

6. Current objective

Make GTK 3, GTK 4, Qt 5 and Qt 6 applications share the same Catppuccin Macchiato color palette.

Desired consistency:

Window backgrounds
Widget backgrounds
Text colors
Buttons
Selection highlights
Hover states
Icons and fonts

GTK theme and Kvantum theme should use matching Macchiato variants.

Some KDE applications may additionally use KDE-specific color schemes.

7. Outstanding tasks
Confirm Kvantum theme selection in kvantum.kvconfig.
Confirm QT_QPA_PLATFORMTHEME is no longer set to qt6ct.
Test Qt applications after restarting Hyprland.
Identify why Qt applications looked visually incorrect.
Check Qt 5 and Qt 6 support.
Ensure GTK 3 and GTK 4 both use the intended theme.
Finish GNOME Keyring socket/D-Bus activation and automatic unlocking.
8. Useful commands

Inspect Kvantum:

bash
cat ~/.config/Kvantum/kvantum.kvconfig


Inspect Qt environment:

bash
env | grep '^QT_'


Inspect installed Qt packages:

bash
pacman -Q | grep -E 'qt5-base|qt6-base|kvantum|qt5ct|qt6ct'


Inspect GNOME Keyring:

bash
systemctl --user status gnome-keyring-daemon
systemctl --user status gnome-keyring-daemon.socket


Inspect GTK configuration:

bash
gsettings get org.gnome.desktop.interface gtk-theme


Important: Do not reinstall everything or blindly add more environment variables. First inspect the current configuration and fix the remaining conflicts.
