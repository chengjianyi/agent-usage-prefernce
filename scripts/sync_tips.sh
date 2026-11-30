#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENC_FILE="${ENC_FILE:-$ROOT_DIR/rules/dev-review-eval-tips.md.enc}"
TARGET_RULE_PATH="${TARGET_RULE_PATH:-$HOME/.gemini/config/rules/dev-review-eval-tips.md}"

find_openssl() {
  local candidates=(
    "${OPENSSL_BIN:-}"
    "/opt/homebrew/opt/openssl@3/bin/openssl"
    "/opt/homebrew/anaconda3/bin/openssl"
    "/usr/local/opt/openssl@3/bin/openssl"
    "$(command -v openssl 2>/dev/null || true)"
  )
  local bin
  for bin in "${candidates[@]}"; do
    [[ -n "$bin" && -x "$bin" ]] || continue
    if "$bin" version 2>/dev/null | grep -qi "LibreSSL"; then
      continue
    fi
    if "$bin" enc -help 2>&1 | grep -q -- "-pbkdf2"; then
      printf '%s\n' "$bin"
      return 0
    fi
  done
  echo "Error: OpenSSL with -pbkdf2 support is required (set OPENSSL_BIN or install openssl@3)." >&2
  exit 1
}

ensure_passphrase() {
  if [[ -z "${TIPS_PASSPHRASE:-}" ]]; then
    read -rs -p "Enter passphrase: " TIPS_PASSPHRASE
    echo >&2
    export TIPS_PASSPHRASE
  fi
  if [[ -z "${TIPS_PASSPHRASE:-}" ]]; then
    echo "Error: passphrase cannot be empty." >&2
    exit 1
  fi
}

usage() {
  cat <<'EOF'
Usage: sync_tips.sh <install|decrypt|encrypt>

Commands:
  install   Decrypt rules/dev-review-eval-tips.md.enc to $TARGET_RULE_PATH
            (default: ~/.gemini/config/rules/dev-review-eval-tips.md)
  decrypt   Decrypt rules/dev-review-eval-tips.md.enc to stdout
  encrypt   Encrypt $TARGET_RULE_PATH to rules/dev-review-eval-tips.md.enc
EOF
}

cmd="${1:-}"
case "$cmd" in
  install)
    OPENSSL="$(find_openssl)"
    ensure_passphrase
    mkdir -p "$(dirname "$TARGET_RULE_PATH")"
    "$OPENSSL" enc -d -aes-256-cbc -pbkdf2 -iter 100000 -salt -a \
      -in "$ENC_FILE" -out "$TARGET_RULE_PATH" -pass env:TIPS_PASSPHRASE
    chmod 600 "$TARGET_RULE_PATH"
    echo "Installed rule to: $TARGET_RULE_PATH" >&2
    ;;
  decrypt)
    OPENSSL="$(find_openssl)"
    ensure_passphrase
    "$OPENSSL" enc -d -aes-256-cbc -pbkdf2 -iter 100000 -salt -a \
      -in "$ENC_FILE" -pass env:TIPS_PASSPHRASE
    ;;
  encrypt)
    OPENSSL="$(find_openssl)"
    ensure_passphrase
    if [[ ! -f "$TARGET_RULE_PATH" ]]; then
      echo "Error: source file not found: $TARGET_RULE_PATH" >&2
      exit 1
    fi
    mkdir -p "$(dirname "$ENC_FILE")"
    "$OPENSSL" enc -aes-256-cbc -pbkdf2 -iter 100000 -salt -a \
      -in "$TARGET_RULE_PATH" -out "$ENC_FILE" -pass env:TIPS_PASSPHRASE
    echo "Encrypted rule to: $ENC_FILE" >&2
    ;;
  *)
    usage >&2
    exit 1
    ;;
esac
