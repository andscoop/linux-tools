#!/usr/bin/env bash
# Link `mon` into ~/.local/bin, install the hotplug service, tray autostart and launcher entries.
set -e
here="$(cd "$(dirname "$0")" && pwd)"
mkdir -p ~/.local/bin ~/.config/systemd/user ~/.config/autostart ~/.local/share/applications
ln -sf "$here/mon" ~/.local/bin/mon
cp "$here/mon-watch.service" ~/.config/systemd/user/
cp "$here/mon-tray.desktop" ~/.config/autostart/
for f in "$here"/mon-*-toggle.desktop; do
  sed "s|@HOME@|$HOME|" "$f" > ~/.local/share/applications/"$(basename "$f")"
done
systemctl --user daemon-reload
systemctl --user enable --now mon-watch.service
echo "installed. start the tray now with: nohup mon tray >/dev/null 2>&1 &"
