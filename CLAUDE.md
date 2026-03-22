# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

macOS tool to automatically kill the `idleassetsd` process which consumes excessive network bandwidth. Runs as a background daemon checking every 0.5 seconds, managed via cron job for auto-start on boot.

## Build & Install

```bash
# Build .pkg installer
./build_pkg.sh

# Install from source (copies to /usr/local/bin, sets up cron @reboot)
sudo ./install.sh

# Install from .pkg
sudo installer -pkg dist/killidleassetsd.pkg -target /

# Uninstall
sudo ./uninstall.sh
```

## CLI Usage

```bash
sudo killidleassetsd start     # Start daemon in background
sudo killidleassetsd stop      # Stop daemon
sudo killidleassetsd restart   # Restart daemon
sudo killidleassetsd status    # Show running status
sudo killidleassetsd run       # Run in foreground (debug)
```

## Architecture

- `src/killidleassetsd` — Shell script CLI tool with start/stop/status/run subcommands. Daemon loop uses `pgrep` + `kill -9` every 0.5s. PID file at `/var/run/killidleassetsd.pid`, log at `/var/log/killidleassetsd.log`.
- `install.sh` / `uninstall.sh` — CLI install/uninstall, manages root crontab `@reboot` entry.
- `build_pkg.sh` — Builds `.pkg` using `pkgbuild`. Payload goes to `/usr/local/bin/`, pre/postinstall scripts handle daemon lifecycle and cron setup.
- `scripts/preinstall` / `scripts/postinstall` — Run by macOS Installer during .pkg install.
