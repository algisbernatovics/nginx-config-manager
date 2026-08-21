# Nginx Configuration Manager

Small Bash UI for working with Nginx site configs under:

- `/etc/nginx/sites-available`
- `/etc/nginx/sites-enabled`

It is meant for local server maintenance and for quickly enabling, disabling, editing, or removing site configs without manually switching between directories.

## What It Shows

The menu groups `sites-available` into four columns on one row: `.local` | `.test` | `.legacy` | other. Column width adapts to your terminal; long names truncate with `…`.

- `.local` — standalone host projects under `/var/www/{project}`
- `.test` — new ai-* stack apps (Go backend + Next.js)
- `.legacy` — legacy PHP sites inside `/var/www/ai-*`
- other — special-case configs without those suffixes

Each row shows:

- the menu number to select
- whether the config is currently enabled or disabled
- the config file name

The number is global across all visible configs. Select that number, then choose the action you want.

## Typical Workflow

1. Run the script.
2. Find the config in the correct column.
3. Enter its number.
4. Choose one of the available actions:
   - `e` to enable
   - `d` to disable
   - `ed` to edit
   - `r` to remove a disabled config
   - `a` to add a new config
   - `0` to exit

## Requirements

- Bash
- Nginx
- `sudo` access for `/etc/nginx/sites-available` and `/etc/nginx/sites-enabled`

Optional but useful:

- `nano` or another editor set in `EDITOR` or `VISUAL`

## Run It

```bash
cd /home/algis/Documents/Ino/tools/nginx-conf-manager
chmod +x main.sh
./main.sh
```

## Files In The Repo

- `main.sh` starts the menu loop.
- `list.sh` collects configs and prints the colored four-column menu.
- `choice.sh` handles selection and the action prompt.
- `enable.sh` creates the enabled symlink and restarts Nginx.
- `disable.sh` removes the enabled symlink and restarts Nginx.
- `edit.sh` opens the config in your editor and restarts Nginx after close.
- `remove.sh` deletes disabled configs only.
- `add.sh` creates a new config template.
- `config.sh` stores paths, colors, and helper functions.

## Config Naming Rules

The menu is designed to make these naming conventions obvious:

- `.local` — host project vhost (`/var/www/{project}`)
- `.test` — ai-* migrated stack (web/admin/api proxies)
- `.legacy` — ai-* legacy PHP/CMS site
- other names are special-case configs

If a config is already enabled, the menu shows it as `[ON]`.
If it is only present in `sites-available`, the menu shows it as `[OFF]`.

## Creating A New Config

When you choose `a`, the script creates a basic PHP site template with:

- `server_name <name> <name>.local`
- `/var/www/<name>/public` as the root
- PHP routed through `php8.2-fpm`

Adjust the generated file if the site needs a different root, port, PHP version, or reverse proxy setup.

## Safe Usage Notes

- Disable a config before removing it.
- If `edit` or `enable` points to a missing file, check whether the config was already moved to the backup folder.
- If you see a symlink in `sites-enabled` but the target file is gone, remove the stale link.
- Run `nginx -t` before reloading if you make manual changes outside this tool.

## Suggested Team Workflow

For a teammate:

- Use the menu for routine enable/disable/edit operations.
- Keep `.local`, `.test`, and `.legacy` naming consistent.
- Move retired configs into the backup folder instead of deleting them by hand if you want a rollback path.
- Prefer editing through this tool so Nginx is restarted consistently.

## Troubleshooting

- If the list looks stale, refresh the shell and rerun the script.
- If an enabled entry still appears as `[OFF]`, the symlink may be broken.
- If a config does not show up, confirm it is in `sites-available` and not in the backup folder.

## Notes

This tool is intentionally simple Bash. It is not a full Nginx manager daemon; it just wraps the filesystem operations and restarts Nginx when needed.
