# Voyager CLI

Voyager CLI is a small command line tool that fetches live NASA Voyager 1 and Voyager 2 **Earth distance** and **velocity** ephemeris data directly from NASA/JPL’s **Horizons API**.  
The script caches an hourly ephemeris window locally, interpolates live distance and velocity to the current second, and prints the current distance, velocity, one-way light time, and change since your last run.

When used with the `watch` command, the output updates smoothly every second without spamming NASA’s servers.

---

## Installation (User Mode – Recommended)

This installs `voyager` into your `~/bin` directory.

### Option 1 — One line install
```bash
curl -fsSL https://raw.githubusercontent.com/oneSevenAR/Voyager-CLI/main/install.sh | bash
```

### Option 2 — Safer manual installation
```bash
curl -fsSL https://raw.githubusercontent.com/oneSevenAR/Voyager-CLI/main/install.sh -o install.sh
bash install.sh
```

After installation, open a new terminal or run:
```bash
source ~/.bashrc
```

---

## Installation (System Wide)

This installs `voyager` into `/usr/local/bin`, which requires `sudo`.

```bash
curl -fsSL https://raw.githubusercontent.com/oneSevenAR/Voyager-CLI/main/install.sh -o install.sh
sudo bash install.sh --system
```

---

## Usage

To print current Voyager distances:
```bash
voyager
```

For live updates every second:
```bash
watch -n 1 -t voyager
```

To force a fresh fetch from NASA JPL Horizons (bypassing the hourly cache):
```bash
voyager --refresh
```

---

## What This Tool Does

- Fetches live Earth-centered ephemeris data for Voyager 1 (`-31`) and Voyager 2 (`-32`) from NASA/JPL’s Horizons API
- Caches the hourly ephemeris window locally in `~/.cache/voyager_ephem_cache` for instant updates
- Interpolates live Earth distance (km & AU) and Earth-relative velocity (km/s) to the current second
- Computes one-way light time (`hh:mm:ss`)
- Tracks Earth distance change since the previous run (`~/.cache/voyager_last_run`)

---

## Requirements

- `bash`
- `curl`
- `awk`

---

## Uninstall

### User mode
```bash
rm -f ~/bin/voyager ~/.cache/voyager_ephem_cache ~/.cache/voyager_last_run
```

### System mode
```bash
sudo rm -f /usr/local/bin/voyager
rm -f ~/.cache/voyager_ephem_cache ~/.cache/voyager_last_run
```

---

## Repository

https://github.com/oneSevenAR/Voyager-CLI
