# ii-mission-control

A brutalist dark theme for the [illogical-impulse](https://github.com/end-4/dots-hyprland) Quickshell desktop on Hyprland, inspired by launch broadcasts.

![Desktop](docs/desktop.png)

![Top bar](docs/bar.png)

![Lock screen](docs/lock.png)

- Pure black and white, square corners, 1px borders, no blur, shadow or transparency
- System readings left of the workspaces; date, time, mission counter, media, volume, controls and weather on the right
- An engine cluster for the CPU: one dot per thread, lit by its load
- Arc gauges for things that change fast (GPU, network) and tank bars for things that fill up (memory, video memory, disks, volume, battery)
- A media dial that shows track progress; click it for the controls
- A mission counter next to the local time: `T-` while a Pomodoro runs, `T+` for the stopwatch, and time since boot otherwise
- Workspaces drawn as events on a timeline
- A desktop laid out like a launch broadcast: processor and network dials on the left, the mission counter above a timeline of the day with sunrise, sunset and boot, and date, time and weather on the right. A marker climbs the ascent track on the wallpaper through the day, or through a Pomodoro while one runs
- A matching hyprlock lock screen with the time, `T+` counter and system readings
- D-DIN type, sharp icons and an original 4K wallpaper
- GTK, Qt and lock screen colours follow in greyscale. The terminal is pure black with normal ANSI colours
- Red is kept for warnings, such as a nearly full disk or a critical notification

Not affiliated with SpaceX. It contains no SpaceX logos or images.

## Install

You need illogical-impulse installed and started once.

```sh
git clone https://github.com/dcbert/ii-mission-control
cd ii-mission-control
./mission-control install
```

No root needed. Your previous settings and wallpaper are saved.

## Commands

| Command | What it does |
|---|---|
| `./mission-control install` | Install, or update after `git pull` |
| `./mission-control status` | Show what is applied |
| `./mission-control apply` | Re-apply the shell files by hand |
| `./mission-control uninstall` | Remove everything and restore the previous settings and wallpaper |

## How it survives updates

Updating illogical-impulse overwrites its Quickshell files. A systemd user unit notices this and applies the theme again about 10 seconds later.

- The edits in `edits.py` only apply where the stock text still matches. A file that changed too much is left as it is, and you get a notification.
- After each change the tool checks that the running shell loaded. If it did not, if the bar is missing or if a widget reports errors, the shell files are restored.

The lock screen is written to `~/.config/hypr/hyprlock.conf`, which updates leave alone once it exists. Run `install` again after moving to a screen with a different resolution, because its sizes are set at install time. The same goes for fingerprint unlock, which is turned on if `fprintd` has a finger enrolled for you.

Window borders go in `~/.config/hypr/custom/`, which updates do not touch.

## Limits

- The gauges are for the horizontal bar. The vertical bar gets the colours and shapes only.
- The bar shows less on narrower screens (logical pixels):

  | Width | Gauges |
  |---|---|
  | 3000 and up | Everything |
  | 2500 to 2999 | One network gauge instead of two |
  | 1800 to 2499 | CPU, memory, disk and one network gauge. No volume |
  | Below 1800 | The same, without weather or track titles. The counter shows only while a timer runs |

- The GPU gauges need an NVIDIA card with `nvidia-smi`. They stay off on machines with a battery, because polling would keep the GPU awake.
- The desktop readouts replace the stock desktop clock and weather. Turn the desktop clock on in the settings to hide them.
- The AI sidebar button is hidden. The sidebar still opens with Super+A or a click on the left side of the bar.
- The theme is made for dark mode. Light mode works, with a plain greyscale palette.

## Development

```sh
python3 -m unittest discover -s tests -v
```

The tests need stock illogical-impulse files. They look in `~/.cache/dots-hyprland`; set `II_SOURCE` to use another copy.

## Licences

The D-DIN fonts in `fonts/` are by Datto Inc. under the SIL Open Font License 1.1 (`fonts/OFL-1.1.txt`).
