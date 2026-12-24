# Contributing

Bug reports and small pull requests are welcome.

## How it is built

| Path | What it is |
|---|---|
| `mission-control` | The installer: copies the widgets, applies the edits, checks the result, undoes it |
| `edits.py` | Exact text replacements in stock illogical-impulse files |
| `qml/missioncontrol/` | The new widgets |
| `config.json` | Shell settings the theme changes |
| `hypr/` | Window borders and the lock screen |
| `tools/wallpaper.c` | Draws the wallpaper |

## Rules for edits

- Keep the `old` text as short as possible, so upstream changes break fewer edits.
- Every `new` text must be unique in its file, because uninstalling replaces it with `old` again. A short comment such as `// square` is enough.
- Put new behaviour in a widget and keep the edit to the line that uses it.

## Before you open a pull request

```sh
python3 -m unittest discover -s tests -v
./mission-control install
qs -c ii log | grep -E 'missioncontrol|ERROR'
```

The tests need stock illogical-impulse files, including the `shapes` submodule. They look in `~/.cache/dots-hyprland`; set `II_SOURCE` to `dots/.config/quickshell/ii` in another copy.

Check the bar at 1920x1200 with scale 1.25 as well as on a wide screen. Do not add logos, images or sounds that belong to someone else.
