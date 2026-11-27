# Voyager CLI

> Real-time terminal telemetry dashboard & ASCII visualizer for NASA’s **Voyager 1** and **Voyager 2** spacecraft — powered by the NASA/JPL Horizons API in pure `bash` + `awk`.

<p align="center">
  <img src="assets/preview.svg" alt="Voyager CLI live TUI preview" width="760">
</p>

---

## Highlights

- **Live NASA/JPL Ephemeris** — Pulls Earth-centered range and range-rate directly from NASA/JPL’s [Horizons API](https://ssd-api.jpl.nasa.gov/doc/horizons.html) for Voyager 1 (`-31`) and Voyager 2 (`-32`).
- **True-Proportion Cosmic Scale Map** — Visualizes the Sun, Earth (`1 AU`), Neptune (`30 AU`), the Heliopause (`~120 AU`), and both Voyagers in interstellar space, with instant toggling between **Linear** and **Log** scales.
- **Animated Live TUI (`voyager --live`)** — Flicker-free 10 FPS alternate-screen view with a rolling sub-second distance odometer, twinkling ASCII starfield, and animated Deep Space Network radio pulses.
- **Zero Heavy Dependencies** — Pure `bash`, `curl`, and `awk`. Hourly ephemeris caching keeps updates instant (~30ms) without hammering NASA’s servers.
- **Rich Telemetry** — Distance (`km`, `AU`, `light-days`), Earth-relative velocity (`▲` receding / `▼` approaching), one-way light time & round-trip ping, Mission Elapsed Time since 1977, and distance change since your previous run.

---

## Installation

### User Mode (Recommended)
Installs `voyager` into `~/bin`:

```bash
curl -fsSL https://raw.githubusercontent.com/oneSevenAR/Voyager-CLI/main/install.sh | bash
```

Or download and inspect first:
```bash
curl -fsSL https://raw.githubusercontent.com/oneSevenAR/Voyager-CLI/main/install.sh -o install.sh
bash install.sh
```

Then open a new terminal or reload your shell config (`source ~/.bashrc` or `source ~/.zshrc`).

### System-Wide Mode
Installs `voyager` into `/usr/local/bin` (requires `sudo`):

```bash
curl -fsSL https://raw.githubusercontent.com/oneSevenAR/Voyager-CLI/main/install.sh -o install.sh
sudo bash install.sh --system
```

---

## Usage

```bash
voyager                  # Snapshot TUI dashboard
voyager --live           # Interactive animated live TUI (10 FPS)
voyager --scale log      # Render distance map on a logarithmic scale
voyager --refresh        # Force fresh ephemeris fetch from JPL Horizons
voyager --plain          # Plain text output (ideal for scripts/pipes)
voyager --no-color       # Disable ANSI colors
```

### Live Mode Controls

| Key | Action |
| --- | --- |
| `q` / `Esc` | Quit cleanly (saves run delta) |
| `s` | Toggle **Linear** (true proportion) / **Log** distance scale |
| `r` | Force refresh ephemeris from NASA JPL Horizons |
| `p` / `Space` | Pause / resume animation |

---

## How It Works

1. Queries NASA/JPL Horizons in parallel for Voyager 1 (`-31`) and Voyager 2 (`-32`) over the current 1-hour UTC window (`CENTER='500@399'`, `QUANTITIES='20,21'`).
2. Caches the hourly bracket atomically in `${XDG_CACHE_HOME:-$HOME/.cache}/voyager_ephem_cache` and auto-refreshes when crossing the hour boundary.
3. Interpolates Earth distance and Earth-relative velocity to the exact sub-second timestamp, computes one-way/round-trip light time (`c = 299,792.458 km/s`), and tracks change since your last run in `~/.cache/voyager_last_run`.

---

## Requirements

- `bash`
- `curl`
- `awk`

---

## Uninstall

**User mode:**
```bash
rm -f ~/bin/voyager ~/.cache/voyager_ephem_cache ~/.cache/voyager_last_run
```

**System mode:**
```bash
sudo rm -f /usr/local/bin/voyager
rm -f ~/.cache/voyager_ephem_cache ~/.cache/voyager_last_run
```

---

## Repository

https://github.com/oneSevenAR/Voyager-CLI
