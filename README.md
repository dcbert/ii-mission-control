# ii-mission-control

A brutalist dark theme for the [illogical-impulse](https://github.com/end-4/dots-hyprland) Quickshell desktop on Hyprland, inspired by launch broadcasts.

![Top bar](docs/bar.png)

![Lock screen](docs/lock.png)

- Pure black and white, square corners, 1px borders, no blur, shadow or transparency
- Telemetry in the top bar: arc gauges for CPU, GPU, video memory, memory, disks, download, upload and volume
- A media dial that shows track progress; click it for the controls
- A `T+` counter that runs from boot, next to the local time
- Workspaces drawn as events on a timeline
- A matching hyprlock lock screen with the time, `T+` counter and system readings
- D-DIN type, sharp icons and an original 4K wallpaper
- Terminal, GTK, Qt and lock screen colours follow in greyscale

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
- After each change the tool checks that the running shell loaded. If it did not, the shell files are restored.

The lock screen is written to `~/.config/hypr/hyprlock.conf`, which updates leave alone once it exists. Run `install` again after moving to a screen with a different resolution, because its sizes are set at install time.

Window borders go in `~/.config/hypr/custom/`, which updates do not touch.

## Limits

- The gauges are for the horizontal bar. The vertical bar gets the colours and shapes only.
- The bar shows less on narrower screens (logical pixels):

  | Width | Gauges |
  |---|---|
  | 3000 and up | Everything |
  | 2500 to 2999 | No separate `/home` disk, no volume |
  | 1800 to 2499 | CPU, memory, disk and one network gauge |
  | Below 1800 | CPU, memory and network without labels, no `T+` counter |

- The GPU gauges need an NVIDIA card with `nvidia-smi`. They stay off on machines with a battery, because polling would keep the GPU awake.
- The AI sidebar button is hidden. The sidebar still opens with Super+A or a click on the left side of the bar.
- The theme is made for dark mode. Light mode works, with a plain greyscale palette.

## Development

```sh
python3 -m unittest discover -s tests -v
```

The tests need stock illogical-impulse files. They look in `~/.cache/dots-hyprland`; set `II_SOURCE` to use another copy.

## Licences

The D-DIN fonts in `fonts/` are by Datto Inc. under the SIL Open Font License 1.1 (`fonts/OFL-1.1.txt`).
