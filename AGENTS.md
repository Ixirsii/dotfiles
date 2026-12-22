# Repository guidance

## Purpose and layout

- This repository contains personal dotfiles deployed with GNU Stow.
- `common/` contains configuration shared across operating systems.
- `freebsd/`, `linux/`, `macos/`, and `windows/` are platform packages.
- Symlinks from platform packages into `common/` are intentional. Preserve the
  shared source unless a configuration genuinely differs by platform.

## Platform conventions

- The desktop is FreeBSD only. Hyprland configuration lives in
  `freebsd/.config/hypr/` and uses Lua. The Linux package has no desktop
  configuration.
- Keep platform-specific commands, paths, and integrations isolated in their
  platform packages.
- Hyprland starts the Quickshell bar (`qs`) from `freebsd/.config/quickshell/`.
  `Status.qml` runs the `freebsd/.local/bin/bar-*` helper scripts, which print
  one JSON object per line. Call them by absolute path. `hyprland.lua`
  prepends `~/.local/bin` to `PATH`, but Quickshell may outlive a stale
  environment, and absolute paths keep the bar independent of that.
- `bar-smart` runs `smartctl` through `doas -n`, so it depends on passwordless
  `doas` for `smartctl`.
- Neovim configuration is shared. Prefer one shared Neovim screenshot instead
  of duplicating the same workflow in every platform gallery.

## README scope

- Follow the README rules in `common/opencode/AGENTS.md`, which is stowed as
  the global OpenCode instructions. Update the rules there so every harness
  reading this file works from one copy.

## Documentation

- Keep `README.md` user-facing: installation, dependencies, usage, and visual
  previews belong there.
- Put agent-facing architecture and validation guidance in this file. Track
  temporary work and future tasks in the issue tracker rather than the README.
- Use `macOS` consistently.
- Keep platform screenshot galleries collapsed by default.
- Before publishing screenshots, inspect visible content and metadata for
  public IP addresses, credentials or tokens, notifications, email addresses,
  browser tabs, shell history, and sensitive process details.
- The username, desktop hostname, and private LAN addresses (RFC 1918) may
  appear in screenshots. Do not flag them unless a hostname resolves in public
  DNS or names an internet-facing service.

## Validation

- Run `git diff --check` after edits.
- Use the README's simulated Stow command for each affected platform package
  before applying it.
- Format Hyprland Lua with StyLua and verify it parses before handing off
  changes.
- Lint Quickshell QML with `/usr/local/lib/qt6/bin/qmllint`. Warnings about
  the `Theme` and `Status` singletons and `PopupAnchor` properties are false
  positives; confirm behavior by running `qs -p freebsd/.config/quickshell`.
- New helper scripts in `freebsd/.local/bin/` belong in the `sh -n` and
  ShellCheck lists in `.forgejo/workflows/checks.yml`.
- Distinguish structural or syntax validation from runtime validation in the
  handoff summary.

## Git workflow

- Do not open pull requests for this repository, on GitHub or Forgejo.
- Commit directly to `main`. Push to `origin` only when asked.
