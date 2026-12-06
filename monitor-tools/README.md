# monitor-tools

Tools for sharing one Dell U2723QE (and its built-in KVM) between a Linux PC and a Mac,
on COSMIC (Wayland):

- **Switch monitor**: one command that reads which computer the Dell is showing and toggles to the other.
  The USB keyboard and mouse follow the video input.
- **Layout profiles**: save and restore monitor layouts, matched by monitor model, not connector name.
- **Tray menu**: shows which computer the Dell is on, with a single "Switch monitor" action.
- **Launcher entry**: "Switch Monitor" in the COSMIC launcher.

## Install
```
./install.sh
nohup monitor-tools tray >/dev/null 2>&1 &   # start the tray now (it autostarts at login)
```
Requires `cosmic-randr`, `ddcutil` (with I2C access), and for the tray `python3-gi` and
`gir1.2-ayatanaappindicator3-0.1`. The tray needs COSMIC's status-area applet.

## Commands
```
monitor-tools kvm toggle          switch the Dell to whichever computer it is not on
monitor-tools kvm pc|mac [--keep] switch to a specific input (--keep also holds the layout)
monitor-tools save|apply NAME     save / restore a layout
monitor-tools auto                apply the profile matching the connected monitors
monitor-tools hold on|off         pause / resume automatic layout switching
monitor-tools list | show NAME
monitor-tools watch               daemon (installed as a user service)
monitor-tools tray                tray menu
```
Profiles are stored in `~/.config/monitor-profiles/*.json` (not in this repo).

## How the input switch works
The Dell's input is DDC/CI VCP `0x60`: `0x0f` is DisplayPort-1 (the PC), `0x1b` is USB-C (the Mac).
These are hardcoded for a U2723QE. Edit `DELL_MODEL` and `INPUTS` at the top of the script for other monitors.
In single-input mode the monitor's USB upstream follows the video input. A separate USB-only switch
exists only in PBP/PIP mode (reported by other users as VCP `0xE7`, mode set by `0xE9`). This tool
does not use those undocumented codes.

## Known limits
- **The PC keeps the Dell in its display list when the Dell shows the Mac.** The monitor holds its
  DisplayPort link, so the PC sees no disconnect. The `watch` service therefore cannot react to the
  switch, and the PC's layout does not change on its own. Windows can end up on a blank screen.
- From the Mac, the PC's `kvm toggle` is not reachable. Use the Mac-side tool or the monitor's button.
- The `watch` service reacts to monitors being plugged in or unplugged.
