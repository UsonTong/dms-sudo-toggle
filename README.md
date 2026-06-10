# DMS Sudo Toggle

A small [Dank Material Shell](https://github.com/DankMaterialShell) widget plugin that adds a sudo-on/sudo-off toggle to dankbar.

The plugin is tailored for this machine's existing commands:

- `/usr/local/bin/sudo-on`
- `/usr/local/bin/sudo-off`

`sudo-on` enables a temporary passwordless sudoers rule for `usontong`. `sudo-off` removes it and invalidates cached sudo credentials.

## Behavior

- When the widget is off, clicking it runs the configured `sudo-on` command.
- The default `sudo-on` command uses Polkit, so the system authorization dialog can ask for your password:

  ```bash
  pkexec /usr/local/bin/sudo-on-polkit
  ```

  The helper `/usr/local/bin/sudo-on-polkit` is installed from `scripts/sudo-on-polkit`, and its Polkit action is installed as `/usr/share/polkit-1/actions/local.dms.sudo-toggle.policy`.

- When the widget is on, clicking it runs:

  ```bash
  /usr/local/bin/sudo-off
  ```

- The bar state is based on a real status probe, not a saved boolean. By default it checks for the managed sudoers rule:

  ```bash
  sudo -n test -e /etc/sudoers.d/90-sudo-on-usontong \
    && sudo -n grep -qxF '# Managed by sudo-on/sudo-off for usontong' /etc/sudoers.d/90-sudo-on-usontong
  ```

Because the existing cleanup service removes the sudoers rule during boot, the widget should return to the off state after reboot.

## Install for local development

From this repository:

```bash
ln -s /home/usontong/Repositories/dms-sudo-toggle \
  /home/usontong/.config/DankMaterialShell/plugins/dmsSudoToggle
```

Then reload Dank Material Shell and enable the plugin if needed.

## Install the Polkit authorization flow

The repository includes the files used by the default `pkexec` command:

```bash
sudo install -o root -g root -m 0755 scripts/sudo-on-polkit /usr/local/bin/sudo-on-polkit
sudo install -o root -g root -m 0644 local.dms.sudo-toggle.policy /usr/share/polkit-1/actions/local.dms.sudo-toggle.policy
```

This system also uses a lightweight graphical Polkit agent:

```bash
sudo dnf install -y lxqt-policykit
systemctl --user enable --now lxqt-policykit-agent.service
```

The local user service is stored at `~/.config/systemd/user/lxqt-policykit-agent.service` and starts `/usr/libexec/lxqt-policykit-agent`.

## Settings

The DMS plugin settings page exposes:

- Bar label
- Whether to show the label on horizontal bars
- Toast notifications
- `sudo-on` command
- `sudo-off` command
- Real status command
- Status check interval

## Safety notes

This plugin does not store sudo passwords and does not try to bypass authentication. The default on command uses Polkit (`pkexec`) so your desktop's authorization agent can show a dedicated password dialog.

Do not put passwords in plugin settings or shell commands.

## Validation

Static checks:

```bash
python -m json.tool plugin.json
rg "dmsSudoToggle|PluginComponent|PluginSettings|statusCommand|horizontalBarPill|verticalBarPill|execDetached" .
```

Manual checks in a running DMS session:

1. Confirm the widget appears on dankbar.
2. Click it while off; the system authorization dialog should appear for `sudo-on`.
3. Enter your password if prompted.
4. The widget should turn on after the status probe detects the sudoers rule.
5. `sudo -n true` should succeed.
6. Click the widget while on; it should run `sudo-off`.
7. The widget should turn off after the sudoers rule is removed.
8. `sudo -n true` should fail or require authentication.
