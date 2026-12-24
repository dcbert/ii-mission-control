<div align="center">

# ii-mission-control

**A brutalist dark desktop theme for Hyprland, inspired by launch broadcasts.**

Built on [illogical-impulse](https://github.com/end-4/dots-hyprland) and [Quickshell](https://quickshell.org)

[![test](https://github.com/dcbert/ii-mission-control/actions/workflows/test.yml/badge.svg)](https://github.com/dcbert/ii-mission-control/actions/workflows/test.yml)

[![Mission Control, a desktop theme for Hyprland](docs/poster.png)](https://github.com/dcbert/ii-mission-control/releases/download/v1.0.0/ii-mission-control-x.mp4)

[Watch the video](https://github.com/dcbert/ii-mission-control/releases/tag/v1.0.0) (40 seconds, with sound)

</div>

## Install

You need [illogical-impulse](https://github.com/end-4/dots-hyprland) installed and started once.

```sh
git clone https://github.com/dcbert/ii-mission-control
cd ii-mission-control
./mission-control install
```

No root needed. To go back, run `./mission-control uninstall`: your previous settings, wallpaper and lock screen return.

## What you get

![Desktop](docs/desktop.png)

![Top bar](docs/bar.png)

- **Engine cluster.** One dot per CPU thread, brighter with load
- **Dials and tanks.** Dials for what changes fast (GPU, network), tank bars for what fills up (memory, video memory, disks, volume, battery)
- **Mission counter.** `T-` while a Pomodoro runs, `T+` for the stopwatch, and time since boot otherwise
- **Workspace timeline.** Workspaces as events on a track
- **Broadcast desktop.** Large readouts under the horizon, and a timeline of your day with sunrise, sunset and boot. A marker climbs the ascent track on the wallpaper through the day, or through a Pomodoro
- **Pure black, square, sharp.** 1px borders, no blur, shadows or transparency. Red is only used for warnings
- **The rest follows.** Terminal, GTK and Qt colours, notifications, media controls and sidebars

A matching [hyprlock](https://github.com/hyprwm/hyprlock) screen is included:

![Lock screen](docs/lock.png)

## Commands

| Command | What it does |
|---|---|
| `./mission-control install` | Install, or update after `git pull` |
| `./mission-control status` | Show what is applied |
| `./mission-control apply` | Re-apply the shell files by hand |
| `./mission-control uninstall` | Remove everything and restore what was there before |

## How it survives updates

Updating illogical-impulse overwrites its Quickshell files. A systemd user unit notices this and applies the theme again about 10 seconds later.

- Edits only apply where the stock text still matches. A file that changed too much is left as it is, and you get a notification.
- After each change the tool checks that the shell loaded, that the bar is there and that no widget reports errors. If not, the stock files are restored.
- The tests run every week against the latest illogical-impulse.

## What it changes

| Where | What |
|---|---|
| `~/.config/quickshell/ii` | Edits to about 40 files and one new folder of widgets |
| `~/.config/illogical-impulse/config.json` | Fonts, palette, bar style, desktop widgets, hyprlock as the lock screen |
| `~/.config/hypr/custom/` | One file for borders, and one line in `general.lua` that loads it |
| `~/.config/hypr/hyprlock.conf` | Replaced; the original is kept and restored on uninstall |
| `~/.config/systemd/user` | The unit that re-applies the theme |
| `~/.local/share`, `~/.local/state` | The installed copy, the D-DIN fonts and your previous settings |

The theme itself sends nothing over the network. Weather comes from the stock illogical-impulse service.

## Screen sizes

The bar shows less on narrower screens (logical pixels, after scaling):

| Width | Bar |
|---|---|
| 3000 and up | Everything |
| 2500 to 2999 | One network dial instead of two |
| 1800 to 2499 | CPU, memory, disk and one network dial. No volume |
| Below 1800 | The same, without weather or track titles. The counter shows only while a timer runs |

Laptops also get a battery gauge with the time left.

## Good to know

- The GPU readings need an NVIDIA card with `nvidia-smi`. They stay off on machines with a battery, because polling would keep the GPU awake.
- The dials are made for the horizontal bar. The vertical bar gets the colours and shapes only.
- The window borders need a Hyprland setup with a Lua config, as current illogical-impulse uses. Without it, that step is skipped.
- The desktop readouts replace the stock clock and weather. Turn the desktop clock on in the settings to hide them.
- The AI sidebar button is hidden. Super+A or a click on the left side of the bar still opens the sidebar.
- Run `install` again after changing to a screen with another resolution, or after enrolling a fingerprint. The lock screen is set up at install time.
- The theme is made for dark mode. Light mode works, with a plain greyscale palette.

## Something looks wrong?

Run `./mission-control status`, then `qs -c ii log`. If the shell did not load, the stock files are already back. [Open an issue](https://github.com/dcbert/ii-mission-control/issues/new/choose) with both outputs. To work on the theme, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

[GPL-3.0](LICENSE), like illogical-impulse: `edits.py` quotes parts of its files, and some widgets are modelled on its own. The D-DIN fonts have their own licence, the SIL Open Font License 1.1 (`fonts/OFL-1.1.txt`).

## Credits

- [end-4](https://github.com/end-4) and contributors for illogical-impulse, which this theme builds on
- [Datto](https://www.datto.com/fonts/d-din) for the D-DIN fonts

This is a fan-made project. It is not affiliated with SpaceX and contains no SpaceX logos or images.
