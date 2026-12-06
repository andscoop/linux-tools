# monitor-tools
COSMIC (Wayland) monitor layout profiles, Dell U2723QE input/KVM switching via DDC, and a tray menu.
Profiles are stored in `~/.config/monitor-profiles/*.json` and matched by monitor model, not connector name.
Requires: `cosmic-randr`, `ddcutil`, and for the tray `python3-gi` + `gir1.2-ayatanaappindicator3-0.1`.
Run `./install.sh`, then `monitor-tools` for usage.
