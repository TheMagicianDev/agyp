# agyp

Lightweight, zero-dependency POSIX `sh` wrapper for running multiple isolated **Antigravity CLI (`agy`)** profiles side by side across concurrent terminal sessions.

Instead of overwriting a single shared OS keyring login every time you switch projects, `agyp` isolates each profile into its own data directory (`--app_data_dir`) and file-backed token storage (`AGY_CLI_FORCE_FILE_TOKEN_STORAGE=1`).

## Features

- **Concurrent sessions:** Run `work` and `personal` (or client) accounts simultaneously in separate terminal tabs.
- **Zero dependencies:** Pure POSIX `sh` (`#!/usr/bin/env sh`) — fast startup, no Node/Python/Go runtime required.
- **Shared tooling:** Automatically symlinks `skills`, `mcp`, and `history.jsonl` from `~/.gemini/antigravity-cli` into each profile while keeping auth and session state isolated.
- **Safe defaults:** Strict profile-name validation (`[a-z][a-z0-9_-]{0,31}`), `umask 077` directory/file permissions, atomic `default` pointer updates, and interactive confirmation on `rm`.
- **Diagnostics:** Built-in `doctor` command to inspect the exact binary, path, and environment passed to `agy`.

## Installation

### Direct one-liner from GitHub (replace OWNER/REPO/BRANCH)

```sh
curl -fsSL https://raw.githubusercontent.com/TheMagicianDev/agyp/main/install.sh | sh
```

### Force user-level install (~/.local/bin, no sudo)

```sh
curl -fsSL https://raw.githubusercontent.com/TheMagicianDev/agyp/main/install.sh | sh -s -- --user
```

### Force system-wide install (/usr/local/bin)

```sh
curl -fsSL https://raw.githubusercontent.com/TheMagicianDev/agyp/main/install.sh | sh -s -- --system
```

### Verify

```sh
agyp --help
```

## Quick Start

```sh
# 1. Create and sign in to two profiles
agyp init work
agyp init personal

# 2. List profiles (* marks the default)
agyp list

# 3. Launch concurrent sessions in separate terminals
# Terminal 1 (Project A)
agyp -p work

# Terminal 2 (Project B)
agyp -p personal
```

Pass any extra flags straight through to `agy` after `--`:

```sh
agyp -p work -- --model gemini-3.1-pro
```

## Commands

| Command                                       | Description                                   |
| :-------------------------------------------- | :-------------------------------------------- |
| `agyp -p <profile> [-- <agy args...>]`        | Launch `agy` using `<profile>`                |
| `agyp --profile <profile> [-- <agy args...>]` | Alias for `-p`                                |
| `agyp run [-- <agy args...>]`                 | Launch `agy` using the default profile        |
| `agyp init <profile> [-- <agy args...>]`      | Create a profile directory and run `login`    |
| `agyp list` (`ls`)                            | List all profiles (`*` = default)             |
| `agyp default <profile>`                      | Set the default profile atomically            |
| `agyp login <profile> [-- <agy args...>]`     | Re-authenticate an existing profile           |
| `agyp logout <profile>`                       | Log out of `<profile>`                        |
| `agyp rm <profile> [--force]`                 | Delete a profile (prompts unless `--force`)   |
| `agyp path <profile>`                         | Print the profile's data directory path       |
| `agyp doctor <profile>`                       | Print resolved `AGY_BIN`, paths, and env vars |

## Configuration

Override defaults with environment variables:

| Variable         | Default                                     | Purpose                                                             |
| :--------------- | :------------------------------------------ | :------------------------------------------------------------------ |
| `AGYP_ROOT`      | `${XDG_DATA_HOME:-$HOME/.local/share}/agyp` | Root directory for profiles and `default` file                      |
| `AGY_SHARED_DIR` | `$HOME/.gemini/antigravity-cli`             | Source directory for symlinked `skills`, `mcp`, and `history.jsonl` |
| `AGY_BIN`        | `agy`                                       | Path or name of the underlying Antigravity CLI binary               |

## Security Notes

- **File-backed tokens:** Because `AGY_CLI_FORCE_FILE_TOKEN_STORAGE=1` bypasses the shared OS keyring so profiles do not collide, OAuth tokens are stored as local files inside `$AGYP_ROOT/profiles/<name>/`.
- **Permissions:** `agyp` sets `umask 077` and `chmod 700` on profile directories. Treat `$AGYP_ROOT` like `~/.ssh` — do **not** commit it to Git, sync it to unencrypted cloud storage, or share it.
- **Verify isolation:** After setting up two profiles, run `agyp doctor <profile>` and confirm each concurrent terminal session displays its expected account email.

## License

MIT
