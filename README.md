# quickshell-islands

A minimal, near-black top bar for [Quickshell](https://quickshell.org) built from separate "island" capsules.
Written for [mangoWM](https://github.com/DreamMaoMao/mangowc); it uses no compositor-specific commands apart from `mmsg` for tags.

```
[ tags ][ player ]               [ 22:36 ]                     [ bell ]
                                    └─ calendar + weather        └─ volume + notifications
```

| Capsule | Click opens |
| --- | --- |
| Player | Cover, seek, prev / play / next, player volume |
| Clock (always centred) | Date, month grid, weather |
| Bell | System volume, Do Not Disturb, notification list |

New notifications also slide in as a short toast. Scrolling over the bell changes the system volume.

## Requirements

- Quickshell **0.2+** (uses `qs.` module imports) and Qt 6
- PipeWire (volume)
- An MPRIS player (player capsule)
- `mmsg` from mangoWM (tags)
- Fonts: **Inter** and a **Nerd Font** (`JetBrainsMono Nerd Font` by default, icons are Material Design glyphs)
- Network access for weather (Open-Meteo, no API key)

The shell is the notification daemon. Stop `mako` / `dunst` first, only one can own `org.freedesktop.Notifications`.

## Install

```sh
git clone <this repo> ~/.config/quickshell
qs            # or add `exec qs` to your mangoWM autostart
```

To keep an existing config, clone elsewhere and run `qs -p /path/to/quickshell-islands`.

## Configuration

Everything user-facing is in [`core/Config.qml`](core/Config.qml); colours, sizes and durations are in [`core/Theme.qml`](core/Theme.qml).

Weather location:

```qml
// core/Config.qml
readonly property string weatherName: "Berlin"
readonly property real weatherLatitude: 52.52
readonly property real weatherLongitude: 13.405
readonly property string weatherUnits: "metric"   // or "imperial"
```

```qml
// New York, Fahrenheit
readonly property string weatherName: "New York"
readonly property real weatherLatitude: 40.7128
readonly property real weatherLongitude: -74.006
readonly property string weatherUnits: "imperial"
```

Weather is requested once at start (skipped if the on-disk cache is fresh) and then every `weatherRefreshMinutes`.
After a failed request the last data stays visible, marked "Offline", and a retry happens after `weatherRetryMinutes`.

## Layout

```
shell.qml            entry point, mangoWM tag listener
core/                Config, Theme (design tokens), Icons, Ui (which island is open)
services/            Time, Audio (PipeWire), Media (MPRIS), Notifs (daemon + DND), Weather
components/          Capsule, Island, Slider, Toggle, IconButton, FadeText, Bars
modules/             Bar, capsules, islands, ScreenScope (per-monitor wiring), Tags
```

Key pieces:

- **`Island`**: a transparent overlay window sized for its largest state. Only the animated card is input-active, so it never blocks the windows behind it. Opens slower than it closes.
- **`Capsule`**: bar item with the same height and radius as the tags; the border only appears on hover and while its island is open.
- **`MediaCapsule`**: width is clamped so a long title is elided instead of widening the bar; changes between titles cross-fade and the width animates.
- **`Weather`**: Open-Meteo over `XMLHttpRequest`, cached via `Quickshell.cachePath`, with a request watchdog.

## Notes

- The playback indicator in the player capsule animates while music plays. It is not audio-reactive.
- Do Not Disturb resets when Quickshell restarts; stored notifications survive a config reload.
