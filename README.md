# Arch Linux Scripts & Dotfiles

My personal collection of scripts, dotfiles, and configuration files for Arch Linux.

This repository serves as a version-controlled backup of my workstation environment, allowing me to track changes, recover previous configurations, and recreate my setup following a system failure or fresh installation.

It also contains a growing collection of utilities that automate everyday tasks, system maintenance, development workflows, and media processing.

## Environment

| Component | Software |
|---|---|
| Operating System | Arch Linux |
| Window Manager | Sway |
| Display Protocol | Wayland |
| Shell | Zsh / Bash |
| Terminal Emulator | Alacritty |
| Status Bar | Waybar |
| Application Launcher | Rofi |
| Notification Daemon | Mako |
| Terminal Multiplexer | Tmux |
| Text Editor | Vim |
| Package Manager | Pacman |

## Repository Structure

```text
~/.scripts/
├── config/
│   ├── alacritty/       Terminal configuration
│   ├── autostart/       Startup applications
│   ├── fontconfig/      Font configuration
│   ├── mako/            Desktop notifications
│   ├── rofi/            Application launcher
│   ├── sway/            Window manager configuration
│   ├── systemd/         Systemd configuration
│   ├── waybar/          Status bar configuration
│   └── zsh/             Shell configuration and aliases
├── dotFiles/
│   ├── res/
│   │   ├── icons/       Custom application icons
│   │   └── wallpapers/  Desktop backgrounds
│   ├── bash_profile
│   ├── bashrc
│   ├── tmux.conf
│   └── vimrc
├── lists/               Package inventories
├── yubico/              YubiKey resources
├── setup.sh             Initial system setup
└── ...                  Standalone scripts and utilities
```

## Installation

This repository is designed to reside in `~/.scripts/`.

```bash
git clone https://github.com/rassawyer/.scripts.git ~/.scripts
cd ~/.scripts
```

Add the directory to your `PATH` to make the scripts available from anywhere in the terminal.

```bash
export PATH="$HOME/.scripts:$PATH"
```

This is already included in the provided Bash and Zsh configurations.

### System Setup

The `setup.sh` script is intended to automate portions of the initial workstation configuration, including:

- Installing Git.
- Updating the local repository.
- Backing up existing configuration files.
- Creating configuration symlinks.
- Installing NetworkManager dispatcher scripts.
- Installing the Android Repo utility.

> [!WARNING]
> This is a personal configuration repository. Review `setup.sh` before executing it. It modifies existing configuration directories and system files. Some configuration paths need to be updated to match the current repository structure.

## Scripts

### System Maintenance

| Script | Description |
|---|---|
| `pacmanscript` | Performs system updates, backups, cache cleanup, and package inventory synchronization. |
| `reflectorscript` | Retrieves, ranks, and installs an updated Pacman mirrorlist. |
| `pkglsts` | Generates package inventories. |
| `syncup` | Commits and pushes this machine’s inventories only on `current`. |
| `setup.sh` | Automates portions of the initial workstation setup. |

### Desktop & Session Management

| Script | Description |
|---|---|
| `startup` | Handles desktop startup tasks. |
| `sway-run` | Launches a Sway session. |
| `sway_background` | Manages desktop backgrounds. |
| `lockscreen` | Locks the current desktop session. |
| `numlock` | Controls Num Lock. |
| `volumectl` | Controls system audio volume. |

### Networking

| Script | Description |
|---|---|
| `Set_IP_ENV.sh` | NetworkManager dispatcher script that triggers local IP updates. |
| `update_local_ip.sh` | Determines the local IPv4 address and makes it available to the shell. |
| `restore_vpn.sh` | Restores VPN connectivity. |
| `wifiPassword.zsh` | Retrieves saved Wi-Fi passwords from NetworkManager. |

### Development

| Script | Description |
|---|---|
| `github` | GitHub-related utility. |
| `tmuxDev` | Creates a Tmux development environment. |
| `esp-idf.zsh` | Loads the Espressif IoT Development Framework environment. |
| `repo` | Google's Repo utility for managing multiple Git repositories, particularly Android source trees. |

### Media Processing

| Script | Description |
|---|---|
| `ImportCD` | Imports audio CDs. |
| `gopro-import.zsh` | Automates importing GoPro footage. |
| `gopro_video.sh` | Processes GoPro video files. |
| `video_optimize.sh` | Optimizes video files. |
| `resolve.zsh` | DaVinci Resolve utility. |

### Authentication

| Script | Description |
|---|---|
| `yubiauth` | YubiKey authentication utility. |
| `yubico/` | Supporting Yubico resources. |

## System Maintenance Workflow

The `pacmanscript` utility automates my routine Arch Linux maintenance.

```bash
pacmanscript
```

It performs the following operations in order:

1. Summarizes the planned maintenance.
2. Creates a timestamped backup of the local Pacman database.
3. Performs a full system upgrade.
4. Cleans the package cache.
5. Updates the filesystem search index.
6. Regenerates package inventories.
7. Checks for orphaned packages.
8. Runs `syncup` to publish inventories when on `current`.

Pacman database backups are stored in `~/.bak/`.

> [!NOTE]
> Run `pacmanscript` as a regular user. Each sudo password prompt explains which operation needs elevated privileges. Your system's sudo policy controls credential caching.

### Mirror Management

```bash
reflectorscript
```

Uses Reflector to select up to ten recently synchronized HTTPS mirrors in the United States, ranked by download rate.

The existing mirrorlist is backed up before replacement.

## Package Inventories

Copy `machine.env.example` to `machine.env` if the local file is missing. Replace `<hostname>` with the machine’s unique hostname in `MACHINE_ID`. Use letters, digits, underscores, and hyphens. The scripts read this value from the file on every run.

Run `pkglsts` to regenerate all three files under `~/.scripts/lists/<hostname>/` without upgrading or publishing. Run `syncup` to commit and push all three for this machine. It only publishes from `current` to its matching upstream branch when their tips agree. Other branches leave the generated files in the working tree. If the branches differ, reconcile them and rerun `syncup`.

| File | Contents |
|---|---|
| `official.list` | Explicitly installed packages available in configured repositories. |
| `manual.list` | Explicitly installed foreign packages, including AUR and locally installed packages. |
| `installed.list` | All installed packages and their versions. |

### Restoring Packages

Reinstall explicitly installed repository packages using:

```bash
. "$HOME/.scripts/machine.env"
sudo pacman -S --needed - < "$HOME/.scripts/lists/${MACHINE_ID:?}/official.list"
```

Foreign packages should be reviewed and installed separately using the appropriate AUR helper or original installation method.

## Automatic Local IP Detection

NetworkManager dispatcher scripts automatically update local IP information when network connections change.

```text
Network connection changes
            │
            ▼
      NetworkManager
            │
            ▼
      Set_IP_ENV.sh
            │
            ▼
    update_local_ip.sh
            │
            ▼
   Shell environment files
```

The generated environment files can be sourced by the shell to make the current local IP address available through environment variables.

This allows scripts and development tools to reference the current network address without hardcoding it.

## Dependencies

Dependencies vary by script. Common dependencies include:

- Bash
- Zsh
- Git
- Pacman
- pacman-contrib
- Reflector
- NetworkManager
- Sway
- Waybar
- Rofi
- Tmux
- FFmpeg

Individual scripts may require additional packages, hardware, or system configuration.

## Project Status

This repository is actively maintained alongside my personal workstation and evolves as my requirements change.

Some scripts are experimental, hardware-specific, or written for a particular workflow. Older scripts may require modification before use on another system.

As always, read and understand a script before executing it, especially if it requires elevated privileges.
