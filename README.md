# Nginx Configuration Manager

Terminal menu for managing Nginx `sites-available` and `sites-enabled`.

## What it does

- Lists configs in three blocks: `.local`, `.test`, and everything else
- Highlights enabled and disabled entries with color
- Enables, disables, edits, removes, and creates configs
- Restarts Nginx after config changes

## Requirements

- Bash
- Nginx
- `sudo` access to manage `/etc/nginx/sites-available` and `/etc/nginx/sites-enabled`

## Run

```bash
cd /home/algis/Documents/Ino/tools/nginx-conf-manager
chmod +x main.sh
./main.sh
```

## Layout

- Left column: `.local` configs
- Middle column: `.test` configs
- Right column: all other configs

Each entry shows whether it is enabled or disabled.

## Notes

- `add.sh` creates a basic PHP server block for a new site.
- `edit.sh` uses `EDITOR` or `VISUAL`, with `nano` as fallback.
- `remove.sh` only removes disabled configs.
