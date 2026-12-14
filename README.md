# quickshell-islands

A minimal, near-black top bar for [Quickshell](https://quickshell.org), built from separate "island" capsules.
Written for [mangoWM](https://github.com/DreamMaoMao/mangowc): the only compositor-specific piece is `mmsg` for tags.

```
[ tags ][ player ]               [ 22:36 ]                     [ bell ]
                                    └─ calendar + weather        └─ volume + notifications
```

| Capsule | Click opens |
| --- | --- |
| Player | Cover, seek, prev / play / next, player volume |
| Clock (always centred) | Date, month grid, weather for your location |
| Bell | System volume, Do Not Disturb, notification list |

Islands grow out of their capsule and fold back into it. Nothing opens on hover; clicking outside closes the island.
A new notification slides out of the bell as a short toast (on one monitor only). Scrolling over the bell changes the system volume.

## Requirements

- Quickshell **0.2+** (uses `qs.` module imports) and Qt 6
- PipeWire (volume) and an MPRIS player (player capsule)
- `mmsg` from mangoWM (tags)
- Fonts: **Inter** and a **Nerd Font** (`JetBrainsMono Nerd Font` by default; icons are Material Design glyphs)
- Network access for weather (Open-Meteo, no API key)
- Optional: `geoclue` for automatic location (see below)

The shell is the notification daemon. Stop `mako` / `dunst` first, only one program can own `org.freedesktop.Notifications`.

## Install

```sh
git clone <this repo> ~/.config/quickshell
qs            # or add `exec qs` to your mangoWM autostart
```

To keep an existing config, clone elsewhere and run `qs -p /path/to/quickshell-islands`.

## Configuration

Everything user-facing is in [`core/Config.qml`](core/Config.qml). Colours, sizes and animation timing are in [`core/Theme.qml`](core/Theme.qml);
`animationSpeed` in Config scales every animation at once.

### Weather location

There is no built-in default location. It is resolved once at startup by `services/Location.qml`, in this order:

| `locationSource` | What happens | Leaves your machine |
| --- | --- | --- |
| `"geoclue"` (default) | Asks the system location service (GeoClue) for a **city-level** fix | whatever GeoClue's own provider receives (see below) |
| `"ip"` | Looks up an approximate position from your IP via [ipwho.is](https://ipwho.is) | your IP address, to ipwho.is |
| `"manual"` | Uses `manualCity` or `manualLatitude` / `manualLongitude` | city name only, to Open-Meteo geocoding (nothing for coordinates) |

If the chosen method fails the shell falls back to: manual settings → last known location → IP lookup (only if `ipFallback` is `true`).
If nothing works the calendar says so and tells you what to set; it never guesses.

In every case the weather request itself contains coordinates **rounded to 0.01° (about 1 km)**. A GeoClue / IP fix is cached for
`locationCacheHours` (24 h), so there is no continuous tracking and no repeated lookups. To force a new lookup, delete `~/.cache/quickshell/by-shell/*/location.json`
or restart after changing the source.

```qml
// core/Config.qml: pick a city by name
readonly property string locationSource: "manual"
readonly property string manualCity: "Berlin"
```

```qml
// exact coordinates, with a label
readonly property string locationSource: "manual"
readonly property var manualLatitude: 40.7128
readonly property var manualLongitude: -74.006
readonly property string manualName: "New York"
readonly property string weatherUnits: "imperial"   // °F
```

The location name above the weather is the city you typed, the provider's city (IP), or "Current location".
`reverseGeocode: true` looks up a city name for GeoClue fixes via bigdatacloud.net; it sends the rounded coordinates there, so it is off by default.

### GeoClue setup

GeoClue only answers apps it has authorised. This shell uses GeoClue's `where-am-i` demo client (shipped in the `geoclue` package) once per lookup, so it must be allowed:

```ini
# /etc/geoclue/geoclue.conf
[where-am-i]
allowed=true
system=false
users=
```

then `sudo systemctl restart geoclue` (it is D-Bus activated, so starting it is usually automatic).
GeoClue itself locates a desktop machine through a network provider (Wi-Fi / IP based), configured in `geoclue.conf`. That part is GeoClue's, not this shell's.
If the demo binary is missing or not authorised, the calendar shows the reason and the fallback chain above applies.

### Weather updates

Requested at start (skipped when the on-disk cache is fresh), then every `weatherRefreshMinutes` (30). After a failed request the last forecast stays visible
marked "Offline", and a retry happens after `weatherRetryMinutes` (5). Changing the location refreshes the forecast immediately.

### Toasts on multiple monitors

A toast appears on **one** monitor: `toastMonitor` in Config, or the first monitor when empty. Islands open on the monitor whose capsule you clicked.

## Layout

```
shell.qml            entry point, mangoWM tag listener
core/                Config, Theme (design tokens), Icons, Ui (which island is open)
services/            Time, Audio (PipeWire), Media (MPRIS), Notifs (daemon + DND), Location, Weather
components/          Capsule, Island, Reveal, Slider, Toggle, IconButton, FadeText, Bars
modules/             Bar, capsules, islands, ScreenScope (per-monitor wiring), Tags
```

- **`Island`**: one `progress` value (0 → 1) drives the card's position, size and corner radius, so the capsule itself morphs into the island. A transparent overlay window sized for the largest state; only the card takes input.
- **`Reveal`**: groups of island content fade and rise in one after another once the island is open far enough.
- **`Capsule`**: bar item with the same height and radius as the tags; a hairline border appears on hover and while its island is open.
- **`MediaCapsule`**: width is clamped (and kept off the clock), so a long title is elided instead of widening the bar.
- **`Weather`**: Open-Meteo over `XMLHttpRequest`, cached via `Quickshell.cachePath`, with a request watchdog.

The accent `#7DD3FC` marks state only: active / occupied tags, playing, unread count, Do Not Disturb, playback progress.

## Notes

- The playback indicator in the player capsule animates while music plays. It is not audio-reactive.
- Do Not Disturb resets when Quickshell restarts; stored notifications survive a config reload.
- A toast goes to a fixed monitor; there is no focused-monitor detection.

## License

Not chosen yet. Until a licence file is added, the code is "all rights reserved" by default.
