# Backup

`backup` copies the folders listed in `~/.config/backup/backup.json` to cloud
storage with [rclone](https://rclone.org/). Linux and Mac only so far, and not yet
tested on a Mac.

## Setup

1. Install `zsh`, `stow`, `rclone` and `jq`.
2. Connect rclone to Box. This opens a browser to log in, and prints a login
   token that shouldn't be shared:

   ```sh
   rclone config create box box
   ```

   Do this on each machine; copying `~/.config/rclone/rclone.conf` between
   machines can break the login. Never commit that file.
3. From the repo root (the `mkdir` stops stow from linking all of `~/bin`):

   ```sh
   mkdir -p ~/bin ~/.config/backup
   stow backup
   cp backup/backup.example.json ~/.config/backup/backup.json
   ```

4. Edit `backup.json`, giving each machine its own `remote` folder. It isn't
   tracked here because it's different on each machine.

## Usage

```sh
backup --dry-run     # show what would change
backup               # back up everything
backup documents     # just one job
backup --list
```

## Browsing Box as a folder

```sh
boxmount        # mount Box at ~/box
boxmount -r     # the same, but read-only
boxumount       # wait for uploads to finish, then unmount
```

Without `-r`, changing or deleting files in `~/box` does the same in Box. Use
`boxumount` rather than killing rclone, which leaves a dead mount behind (both
scripts can clear one). `backup` doesn't use the mount.

These need `fuse3` and are for Linux. They aren't ready for a Mac: `rclone mount`
waits a fixed 60 seconds there by default, and `rclone nfsmount`, which rclone
recommends on macOS, isn't used yet.

## Config

| Key | Meaning |
| --- | --- |
| `remote` | `NAME:backups/MACHINE`. Anything outside `backups/` is refused. |
| `maxFileSizeMB` | Skip and report larger files. Box's free plan allows 250. Optional. |
| `keepArchiveDays` | Delete archives older than this. Omit to keep them all. |
| `exclude` | rclone filter patterns for all jobs; a job can add its own. The example skips Mac Photos libraries (`*.photoslibrary/**`), which can be huge. |
| `jobs` | `name`, `source` (starting with `/` or `~/`) and `dest` for each folder. |

## What ends up in the cloud

- `current/` matches the machine as of the last backup.
- `archive/<date and time>/` holds the old versions of files that the backup on
  that date changed or deleted.

To restore, copy from either one:

```sh
rclone copy box:backups/MACHINE/current/Documents ~/restored
```

A job whose source is missing or empty is skipped and reported as failed, so an
unmounted drive can't wipe its backup. Symbolic links and Unix permissions
aren't backed up. The Box login lapses after 60 days without use; fix that with
`rclone config reconnect box:`.
