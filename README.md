# codex-remote

`codex-remote` is a small Linux CLI for setting up and operating Codex remote
control through Codex's managed app-server daemon.

It handles the repeatable operator workflow:

- verify that the Codex CLI is installed;
- verify or initiate first-use authentication;
- bootstrap the managed app-server with remote control enabled;
- show daemon and Unix-socket status;
- generate a short-lived manual pairing code; and
- start, stop, restart, enable, or disable the managed daemon.

The tool is intentionally dependency-free Bash. It does not replace or install
the Codex CLI, and it does not expose the local control socket over TCP.

## Requirements

- Linux with Bash, `pgrep`, and a standard `install` command;
- Codex CLI installed and available as `codex`; and
- an authenticated Codex account.

For a non-standard Codex installation, set `CODEX_BIN=/absolute/path/to/codex`.
For a non-standard Codex home, set `CODEX_HOME=/absolute/path/to/.codex`.

## Install

Clone the repository and install the wrapper into the current user's local bin:

```bash
git clone https://github.com/l3wi/codex-remote.git
cd codex-remote
./install.sh
```

The default destination is `~/.local/bin`. To use another destination:

```bash
CODEX_REMOTE_INSTALL_DIR=/usr/local/bin ./install.sh
```

Make sure the destination is on `PATH`:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

## First-time setup

The Codex CLI is a prerequisite and is deliberately installed separately. The
wrapper's installer only installs `codex-remote`.

If this is a new Codex installation, authenticate first:

```bash
codex-remote login
```

This starts Codex's interactive device-auth flow. After authentication, run:

```bash
codex-remote doctor
codex-remote setup
codex-remote pair
```

`setup` checks the Codex executable and login state before changing daemon
state. It then runs Codex's supported managed-daemon bootstrap and start flow.

The pairing code is short-lived and should be treated as a temporary
credential. Do not put it in shell history, logs, tickets, or chat transcripts.

## Command reference

```text
codex-remote setup       Bootstrap and start the managed remote-control daemon
codex-remote login       Start the interactive first-use login flow
codex-remote doctor      Check CLI, authentication, socket, and daemon state
codex-remote status      Show human-readable daemon and process status
codex-remote status --json
                         Pass through Codex daemon-version JSON
codex-remote pair        Print a human-readable short-lived pairing code
codex-remote pair --json Pass through pairing JSON for automation
codex-remote start       Start/connect to remote control
codex-remote stop        Stop the managed daemon
codex-remote restart     Restart the managed daemon
codex-remote enable      Enable remote control for future daemon starts
codex-remote disable     Disable remote control for future daemon starts
```

## How it works

Codex owns the app-server lifecycle. `codex-remote` is a thin operator layer:

```text
codex-remote setup
        |
        +--> codex login status
        +--> codex app-server daemon bootstrap --remote-control
        +--> codex remote-control start --json
                                      |
                                      v
             ~/.codex/app-server-control/app-server-control.sock
```

Remote clients pair through Codex's remote-control flow. The Unix socket is
local to the host and is not published by this project as a network listener.
SSH, a private mesh/VPN, firewall policy, and host access controls remain the
operator's responsibility.

## Troubleshooting

Run the diagnostic command first:

```bash
codex-remote doctor
```

Common fixes:

- `Codex executable not found`: install Codex or set `CODEX_BIN`.
- `Codex authentication missing`: run `codex-remote login` in an interactive
  terminal, then retry setup.
- `Control socket missing`: run `codex-remote setup` from an independent SSH
  or console session.
- daemon reports `stopped` or `unavailable`: use `codex-remote restart` from an
  independent access path. Restarting the daemon can drop active remote
  sessions.

## Development

Run the dependency-free test suite and syntax checks:

```bash
tests/test_cli.sh
bash -n bin/codex-remote install.sh tests/test_cli.sh
```

The tests use a fake Codex executable and do not modify the live daemon.
