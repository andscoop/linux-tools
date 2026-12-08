# mon

Control one Dell U2723QE (with its built-in KVM) shared by a Linux PC and a Mac, from COSMIC (Wayland).
The command is `mon`.

## Commands
```
mon display toggle          switch the whole Dell to whichever computer it is not showing (single-input mode)
mon display pc|mac [--keep] switch to a specific computer (--keep also holds the layout)
mon pbp toggle              turn PBP (split screen) on/off: PC on the left, Mac on the right, 50/50
mon pbp on|off
mon kvm toggle              in PBP mode only: move the keyboard/mouse (USB) to the other computer
mon rotate MONITOR normal|90|180|270   rotate one monitor (model or connector, partial match ok)
mon layout save|apply NAME  save / restore a monitor layout (by monitor model, not connector name)
mon layout auto|list|show NAME
mon layout hold on|off      pause / resume automatic layout switching
mon watch                   daemon (installed as a user service)
mon vram-reset              bounce to a text VT and back to free VRAM cosmic-comp leaks per PBP toggle (cosmic-comp#1179)
mon tray                    tray menu: Display Toggle, PBP Toggle, KVM Toggle, VRAM Reset, and a Rotate submenu per monitor
                            (results shown as notifications; the menu rebuilds itself when monitors change)
```
The launcher (COSMIC launcher) has "Display Toggle", "PBP Toggle" and "KVM Toggle" entries.

## Install
```
./install.sh
nohup mon tray >/dev/null 2>&1 &
```
Needs `cosmic-randr`, `ddcutil` (I2C access), and for the tray `python3-gi` + `gir1.2-ayatanaappindicator3-0.1`.
Layout profiles are stored in `~/.config/monitor-profiles/*.json` (not in this repo).

## How it works (DDC/CI VCP codes on the U2723QE)
These come from testing on one unit plus [a community gist](https://gist.github.com/lainosantos/06d233f6c586305cde67489c2e4a764d).
They are not documented by Dell.

| Code | Meaning |
|---|---|
| `0x60` | Input source: `0x0f` DisplayPort-1 (PC), `0x1b` USB-C (Mac), `0x11` HDMI-1 |
| `0xE9` | PIP/PBP mode: `0x24` = PBP 50/50, `0x00` = off |
| `0xE7` = `0xFF00` | PBP/PIP only: move the USB upstream (keyboard/mouse) to the other computer. A trigger, not readable state. |
| `0xE5` = `0xF001` | PBP/PIP only: swap the left and right video sources. A trigger. `mon pbp on` uses it so the PC ends up on the left. |

- In **single mode** the USB follows the video input, so `display toggle` moves keyboard and mouse too.
- In **PBP** the left half is the `0x60` input and the right half is the other one. The monitor puts the input
  that was active when PBP started on the left, so starting PBP from the Mac puts the Mac on the left.
  `mon pbp on` therefore reads `0x60` after entering PBP and, if it is not `0x0f` (PC), sends `E5 0xF001` to swap.
  The rule is the same on both machines. USB stays where it was until `kvm toggle`.
- Leaving PBP shows the `0x60` input full screen. With the PC on the left that is the PC, so a Mac-side
  `pbp off` should first set `0x60` to the Mac's input (`0x1b`) or the Mac will go blank.
- The monitor often drops DDC writes while it changes mode (`maximum retries exceeded`). `mon` re-sends and
  reads the value back to confirm.
- `mon pbp on` applies the `pbp` layout profile (Dell at 1920x2160, 150%); `mon pbp off` re-applies the matching
  desk layout. COSMIC treats the mode change like a display change, so windows can move to a different workspace
  while PBP is on. They return when PBP is turned off.

## Rotation
`mon rotate` sets the transform with `cosmic-randr`, then re-flows the monitors left to right in their current
order so they do not overlap, and saves the result into the matching profile (`pbp` while the Dell is split,
otherwise the profile for the connected monitors). Without that, `mon pbp off` would re-apply an old layout and
undo the rotation. There is no reliable way on Wayland to ask which monitor the pointer is on, so monitors are
picked by name.

## Known limits
- Hardcoded for a U2723QE: edit `DELL_MODEL`, `INPUTS`, `PBP_ON` at the top of `mon`.
- With the Dell showing the Mac, the PC still sees the Dell as connected, so the PC layout does not change on its own.
- The PC cannot send commands while the Dell is not on its input (single mode), so switch back from the Mac side.
- `mon layout auto` only reacts when monitors are plugged or unplugged (`mon watch`).
