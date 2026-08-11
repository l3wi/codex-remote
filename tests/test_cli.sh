#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "$0")/.." && pwd)"
cli="$repo_dir/bin/codex-remote"
fixture_dir="$(mktemp -d)"
trap 'rm -rf "$fixture_dir"' EXIT
fake="$fixture_dir/fake-codex"
log="$fixture_dir/args.log"

cat >"$fake" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"${FAKE_LOG:?}"
case "$*" in
  "--version") printf 'codex 0.0-test\n' ;;
  "login status") printf 'Logged in using ChatGPT\n' ;;
  "app-server daemon version") printf '{"status":"running","backend":"pid"}\n' ;;
  "app-server daemon bootstrap --remote-control") printf 'bootstrapped\n' ;;
  "remote-control start --json") printf '{"status":"connected"}\n' ;;
  "remote-control pair --json") printf '{"manualPairingCode":"TEST-PAIR","environmentId":"env_test","expiresAt":1}\n' ;;
  *) printf 'ok\n' ;;
esac
EOF
chmod +x "$fake"

export CODEX_BIN="$fake" CODEX_HOME="$fixture_dir/home" FAKE_LOG="$log"
mkdir -p "$CODEX_HOME/app-server-control"
touch "$CODEX_HOME/app-server-control/app-server-control.sock"

[[ "$($cli version)" == "0.1.0" ]]
grep -Fq '"status":"running"' <<<"$($cli status --json)"
grep -Fq '"manualPairingCode":"TEST-PAIR"' <<<"$($cli pair --json)"
$cli setup >/dev/null
grep -Fq 'login status' "$log"
grep -Fq 'app-server daemon version' "$log"
grep -Fq 'remote-control pair --json' "$log"
grep -Fq 'app-server daemon bootstrap --remote-control' "$log"
grep -Fq 'remote-control start --json' "$log"
printf 'all codex-remote tests passed\n'
