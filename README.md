# Nginx Configuration Manager

Small Bash UI for working with Nginx site configs in `/etc/nginx/sites-available` and `/etc/nginx/sites-enabled` — enabling, disabling, editing, adding and removing sites without switching between directories by hand.

## What it does

The menu lists every config in `sites-available`, grouped by name suffix into columns so related sites sit together. Each row shows:

- the number to select
- whether the config is currently enabled (`[ON]`) or only available (`[OFF]`)
- the config file name

Column width adapts to the terminal and long names truncate with `…`.

## Actions

Enter a number, then choose:

| Key | Action |
|---|---|
| `e` | enable — creates the symlink in `sites-enabled` and reloads Nginx |
| `d` | disable — removes the symlink and reloads Nginx |
| `ed` | edit — opens the file in `$EDITOR` (or `nano`) and reloads after saving |
| `r` | remove — deletes a disabled config, moving it to the backup folder first |
| `a` | add — creates a new vhost from a template |
| `0` | exit |

## Requirements

- Bash, Nginx
- `sudo` access for `/etc/nginx/sites-available` and `/etc/nginx/sites-enabled`
- Optional: `nano` or another editor via `EDITOR` / `VISUAL`

## Run it

```bash
git clone https://github.com/algisbernatovics/nginx-config-manager.git
cd nginx-config-manager
chmod +x main.sh
./main.sh
```

## Files

| File | Role |
|---|---|
| `main.sh` | menu loop |
| `list.sh` | collects configs and prints the menu |
| `choice.sh` | selection and action prompt |
| `enable.sh` / `disable.sh` | symlink management + Nginx reload |
| `edit.sh` | opens the config in the editor |
| `remove.sh` | removes disabled configs (with a backup) |
| `add.sh` | creates a new vhost template |
| `config.sh` | paths, colors and shared helpers |

## Safe usage

- Disable a config before removing it.
- If a config is enabled but its target file is gone, remove the stale symlink.
- Run `nginx -t` after manual changes made outside this tool.

## License

MIT — see [LICENSE](LICENSE).
