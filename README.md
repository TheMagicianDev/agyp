# agyp

Run multiple isolated **Antigravity CLI (`agy`)** profiles side by side across concurrent terminal sessions.

Keep accounts like `work` and `personal` separate in different terminal windows or tabs without logging out and back in.

## What It Does

- Runs multiple `agy` accounts simultaneously in separate terminal sessions
- Lets you manage named profiles and set a default
- Checks signed-in account status and quota usage per profile
- Passes extra flags straight through to `agy`
- Lightweight CLI wrapper with no extra dependencies

## Installation

Requires the Antigravity CLI (`agy`) to be installed.

### Homebrew

```sh
brew install TheMagicianDev/tap/agyp
```

### Install Script

```sh
curl -fsSL https://raw.githubusercontent.com/TheMagicianDev/agyp/main/install.sh | sh
```

Force user-level install (`~/.local/bin`, no `sudo`):

```sh
curl -fsSL https://raw.githubusercontent.com/TheMagicianDev/agyp/main/install.sh | sh -s -- --user
```

Force system-wide install (`/usr/local/bin`):

```sh
curl -fsSL https://raw.githubusercontent.com/TheMagicianDev/agyp/main/install.sh | sh -s -- --system
```

Verify:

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

# 3. Check which account is signed in for each profile
agyp status work
agyp status personal

# 4. Run profiles side by side in separate terminals
agyp -p work
agyp -p personal
```

Pass extra flags straight through to `agy` after `--`:

```sh
agyp -p work -- --model gemini-3.1-pro
```

## Commands

| Command | Description |
| :--- | :--- |
| `agyp -p <profile> [-- <agy args...>]` | Launch `agy` using `<profile>` |
| `agyp --profile <profile> [-- <agy args...>]` | Alias for `-p` |
| `agyp run [-- <agy args...>]` | Launch `agy` using the default profile |
| `agyp init <profile> [-- <agy args...>]` | Create a profile and sign in |
| `agyp list` (`ls`) | List all profiles (`*` = default) |
| `agyp default <profile>` | Set the default profile |
| `agyp login <profile> [-- <agy args...>]` | Sign in to a profile |
| `agyp logout <profile>` | Sign out of a profile |
| `agyp status <profile>` | Show the signed-in account for a profile |
| `agyp usage <profile>` | Show quota usage for a profile |
| `agyp link <profile> <relpath>` | Share an item from your home directory with a profile |
| `agyp unlink <profile> <relpath>` | Remove a linked item from a profile |
| `agyp rm <profile> [--force]` | Delete a profile (prompts unless `--force`) |
| `agyp path <profile>` | Print the profile's directory path |
| `agyp doctor <profile>` | Run diagnostics for a profile |

## License

[MIT](LICENSE)
