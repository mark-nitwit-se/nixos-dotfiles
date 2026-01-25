# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

> **⚠️ PUBLIC REPOSITORY WARNING**
>
> This repository is public on GitHub (https://github.com/nitwit-se/nixos-dotfiles).
> **NEVER** add secrets, passwords, API keys, or personal information to any files.
> Use environment variables, separate secret files (in .gitignore), or external secret management.
> Before committing, always verify no sensitive data is included.

## Build Commands

```bash
# Apply configuration changes
sudo nixos-rebuild switch --flake ~/.dotfiles#default

# Update all flake inputs (nixpkgs, home-manager, etc.)
nix flake update

# Rollback to previous generation
nixos-rebuild switch --rollback

# Restart Emacs daemon after config changes
systemctl --user restart emacs
```

## Architecture

This is a NixOS flake-based configuration for a ThinkPad T490 (Intel-only graphics).

### Flake Structure

- **flake.nix** - Entry point defining inputs (nixpkgs-unstable, home-manager, noctalia, zen-browser) and the single NixOS configuration
- **configuration.nix** - System-level config: bootloader (GRUB+ZFS), hardware, services, desktop (GDM + Niri compositor), networking (Tailscale, Syncthing)
- **home.nix** - User environment via home-manager: packages, shell config (Fish), terminal (WezTerm, tmux), browser defaults
- **hardware-configuration.nix** - Auto-generated hardware config (ZFS pools, filesystems)

### Module Organization

Modules are imported in `home.nix`:

- **emacs/emacs.nix** - Emacs 30 (pgtk) with native compilation, runs as systemd user service (daemon mode)
- **emacs/config.org** - Main Emacs config (literate Org mode). **After editing, remind user to run `systemctl --user restart emacs`**
- **niri/niri.nix** - Niri tiling Wayland compositor config in KDL format, includes Noctalia shell integration
- **starship/starship.nix** - Prompt configuration with Fish integration

### Key Patterns

**Flake inputs passed via specialArgs** - Access inputs anywhere:
```nix
inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
```

**Pinned packages** - When nixpkgs version is broken, pin to specific commit:
```nix
pinnedZoomPkgs = import (builtins.fetchTarball { url = "..."; sha256 = "..."; }) { ... };
```

**Home-manager files** - Declarative dotfile management:
```nix
home.file.".claude/settings.json".text = builtins.toJSON { ... };
```

### Where to Add Things

| What | Where |
|------|-------|
| System packages | `configuration.nix` → `environment.systemPackages` |
| User packages | `home.nix` → `home.packages` |
| System services | `configuration.nix` → `services.*` or `systemd.services.*` |
| User services | `home.nix` → `services.*` or `systemd.user.services.*` |
| New module | Create `<name>/<name>.nix`, import in `home.nix` → `imports` |
| Niri keybindings | `niri/niri.nix` → KDL config block |

### Desktop Environment

Primary session is **Niri** (Wayland tiling compositor) with:
- **Noctalia** - Dashboard/launcher shell (Nord theme, plugins: Catwalk, Tailscale)
- **Fuzzel** - Application launcher (Mod+Space) with Nord theme
- **WezTerm** - Terminal (Mod+T)

GNOME is available as fallback session via GDM.

### Noctalia Plugins

Plugin widgets use the `plugin:` prefix in widget IDs:
```nix
{ id = "plugin:catwalk"; }
{ id = "plugin:tailscale"; }
```

Plugin settings go in `pluginSettings`:
```nix
pluginSettings = {
  tailscale = { showIpAddress = false; };
};
```

### Dotfiles Managed by home.file

- `~/.config/fuzzel/fuzzel.ini` - Fuzzel launcher theme
- `~/.claude/settings.json` - Claude Code settings
