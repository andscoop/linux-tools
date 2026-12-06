#!/usr/bin/env bash
# Symlink the program into ~/.local/bin, install the hotplug service and tray autostart.
set -e
here="$(cd "$(dirname "$0")" && pwd)"
mkdir -p ~/.local/bin ~/.config/systemd/user ~/.config/autostart
ln -sf "$here/monitor-tools" ~/.local/bin/monitor-tools
cp "$here/monitor-tools-watch.service" ~/.config/systemd/user/
cp "$here/monitor-tools-tray.desktop" ~/.config/autostart/
mkdir -p ~/.local/share/applications
sed "s|@HOME@|$HOME|" "$here/switch-monitor.desktop" > ~/.local/share/applications/switch-monitor.desktop
systemctl --user daemon-reload
systemctl --user enable --now monitor-tools-watch.service
echo "installed. start the tray now with: nohup monitor-tools tray >/dev/null 2>&1 &"
