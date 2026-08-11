#!/usr/bin/env bash
set -euo pipefail

install_dir="${CODEX_REMOTE_INSTALL_DIR:-${HOME}/.local/bin}"
mkdir -p "$install_dir"
install -m 0755 "$(dirname "$0")/bin/codex-remote" "$install_dir/codex-remote"
printf 'Installed codex-remote to %s\n' "$install_dir/codex-remote"
printf 'Ensure %s is on PATH, then run: codex-remote doctor\n' "$install_dir"
