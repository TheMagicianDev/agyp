#!/usr/bin/env sh
set -eu

REPO_OWNER="${AGYP_REPO_OWNER:-OWNER}"
REPO_NAME="${AGYP_REPO_NAME:-REPO}"
REPO_REF="${AGYP_REPO_REF:-main}"
SCRIPT_PATH="${AGYP_SCRIPT_PATH:-agyp}"
RAW_URL="${AGYP_RAW_URL:-[https://raw.githubusercontent.com/$](https://raw.githubusercontent.com/$){REPO_OWNER}/${REPO_NAME}/${REPO_REF}/${SCRIPT_PATH}}"
SHA256_URL="${AGYP_SHA256_URL:-}"

MODE="auto"
INSTALL_DIR="${INSTALL_DIR:-}"
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: install.sh [options]

Options:
  --user          Install to ~/.local/bin (no sudo required)
  --system        Install to /usr/local/bin (uses sudo if needed)
  --dir <path>    Install to a custom directory
  --url <url>     Override raw script download URL
  --sha256 <url>  Verify downloaded script against a SHA-256 URL
  --dry-run       Print resolved plan without modifying files
  -h, --help      Show this help
EOF
}

die() {
  printf 'install.sh: %s\n' "$*" >&2
  exit 1
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --user) MODE="user"; shift ;;
    --system) MODE="system"; shift ;;
    --dir)
      [ "${2:-}" != "" ] || die "--dir requires a path"
      INSTALL_DIR="$2"; MODE="custom"; shift 2 ;;
    --url)
      [ "${2:-}" != "" ] || die "--url requires a URL"
      RAW_URL="$2"; shift 2 ;;
    --sha256)
      [ "${2:-}" != "" ] || die "--sha256 requires a URL"
      SHA256_URL="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown option: $1" ;;
  esac
done

OS_NAME="$(uname -s 2>/dev/null || echo unknown)"
case "$OS_NAME" in
  Darwin|Linux) ;;
  *) die "unsupported OS: $OS_NAME" ;;
esac

command -v curl >/dev/null 2>&1 || die "curl is required"

USER_BIN="${XDG_BIN_HOME:-$HOME/.local/bin}"
SYS_BIN="/usr/local/bin"

has_sudo() {
  command -v sudo >/dev/null 2>&1 && sudo -n true >/dev/null 2>&1
}

can_sudo_interactive() {
  command -v sudo >/dev/null 2>&1 && [ -t 0 ]
}

if [ -z "$INSTALL_DIR" ]; then
  case "$MODE" in
    user) INSTALL_DIR="$USER_BIN" ;;
    system) INSTALL_DIR="$SYS_BIN" ;;
    auto)
      if [ -w "$SYS_BIN" ] || [ "$(id -u)" -eq 0 ] || has_sudo || can_sudo_interactive; then
        INSTALL_DIR="$SYS_BIN"
      else
        INSTALL_DIR="$USER_BIN"
      fi
      ;;
  esac
fi

TARGET="$INSTALL_DIR/agyp"

run_cmd() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[dry-run] %s\n' "$*"
    return 0
  fi
  "$@"
}

run_privileged() {
  if [ "$(id -u)" -eq 0 ] || [ -w "$INSTALL_DIR" ]; then
    run_cmd "$@"
  elif command -v sudo >/dev/null 2>&1; then
    if [ "$DRY_RUN" -eq 1 ]; then
      printf '[dry-run] sudo %s\n' "$*"
      return 0
    fi
    sudo "$@"
  else
    die "permission denied for $INSTALL_DIR (try --user or --dir)"
  fi
}

verify_sha256() {
  file="$1"
  expected_file="$2"
  expected="$(awk '{print $1}' "$expected_file" | tr -d '[:space:]')"
  [ -n "$expected" ] || die "empty SHA-256 checksum"

  if command -v sha256sum >/dev/null 2>&1; then
    actual="$(sha256sum "$file" | awk '{print $1}')"
  elif command -v shasum >/dev/null 2>&1; then
    actual="$(shasum -a 256 "$file" | awk '{print $1}')"
  else
    die "no SHA-256 tool found (sha256sum or shasum)"
  fi

  [ "$actual" = "$expected" ] || die "checksum mismatch (expected $expected, got $actual)"
}

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT INT TERM

TMP_BIN="$TMP_DIR/agyp"
printf 'Downloading agyp from %s\n' "$RAW_URL"
curl -fsSL "$RAW_URL" -o "$TMP_BIN"
[ -s "$TMP_BIN" ] || die "downloaded script is empty"

if [ -n "$SHA256_URL" ]; then
  TMP_SUM="$TMP_DIR/agyp.sha256"
  curl -fsSL "$SHA256_URL" -o "$TMP_SUM"
  verify_sha256 "$TMP_BIN" "$TMP_SUM"
  printf 'Checksum verified.\n'
fi

run_privileged mkdir -p "$INSTALL_DIR"
if command -v install >/dev/null 2>&1; then
  run_privileged install -m 0755 "$TMP_BIN" "$TARGET"
else
  run_privileged cp "$TMP_BIN" "$TARGET"
  run_privileged chmod 0755 "$TARGET"
fi

printf 'Installed agyp to %s\n' "$TARGET"

case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    printf 'Warning: %s is not in your PATH.\n' "$INSTALL_DIR"
    if [ "$OS_NAME" = "Darwin" ]; then
      printf 'Add: export PATH="%s:$PATH" to ~/.zshrc\n' "$INSTALL_DIR"
    else
      printf 'Add: export PATH="%s:$PATH" to ~/.bashrc or ~/.zshrc\n' "$INSTALL_DIR"
    fi
    ;;
esac

if [ "$DRY_RUN" -eq 0 ]; then
  "$TARGET" --help >/dev/null 2>&1 && printf 'Verification passed: %s --help\n' "$TARGET"
fi
