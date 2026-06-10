# CLAUDE.md

This repository is a local Dank Material Shell plugin implemented as a flat QML project.

## Project overview

dms-sudo-toggle adds a dankbar widget for the local `sudo-on` / `sudo-off` workflow.

The plugin is designed for these local commands:

- `/usr/local/bin/sudo-on`
- `/usr/local/bin/sudo-off`

It displays the real state by probing `/etc/sudoers.d/90-sudo-on-usontong` for the marker written by `sudo-on`.

## Architecture

- `plugin.json` is the DMS plugin manifest.
- `SudoToggleWidget.qml` is the runtime widget and owns status detection plus command execution.
- `scripts/sudo-on-polkit` is the root helper installed to `/usr/local/bin/sudo-on-polkit`.
- `local.dms.sudo-toggle.policy` is the Polkit action installed to `/usr/share/polkit-1/actions/local.dms.sudo-toggle.policy`.
- Important plugin data keys:
  - `label`
  - `showLabel`
  - `onCommand`
  - `offCommand`
  - `statusCommand`
  - `checkIntervalMs`
  - `showNotifications`

## Safety

Never hardcode or store sudo passwords.

The default `onCommand` uses Polkit (`pkexec /usr/local/bin/sudo-on-polkit`) so the desktop authorization agent can show a dedicated password dialog. Keep this behavior unless the user explicitly switches to another secure authentication flow.

## Validation

There is no package manager, build system, or automated test runner. Manual validation is done inside a running Dank Material Shell session.

Useful static checks:

```bash
python -m json.tool plugin.json
rg "dmsSudoToggle|PluginComponent|PluginSettings|statusCommand|horizontalBarPill|verticalBarPill|execDetached" .
```
