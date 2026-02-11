# Fork bridge (macOS) minimal setup

This setup lets you run `fork` inside VS Code Dev Container, and open the matching repo path in Fork GUI on macOS host.

## 1) Start host bridge (on macOS host)

From this repo root, run:

```bash
FORK_BRIDGE_TOKEN=change-me node host/fork-bridge.mjs
```

If you do not want token auth for local testing:

```bash
node host/fork-bridge.mjs
```

Bridge listens on `127.0.0.1:46666`.

## 2) Rebuild and open Dev Container

`.devcontainer/devcontainer.json` already sets:

- `HOST_WS=${localWorkspaceFolder}`
- `CTR_WS=${containerWorkspaceFolder}`
- adds `.devcontainer/bin` to `PATH`

After **Rebuild Container**, `fork` command is available inside container.

## 3) (Optional) Pass token into container

If host bridge uses token, add this to `.devcontainer/devcontainer.json` `remoteEnv`:

```json
"FORK_BRIDGE_TOKEN": "change-me"
```

Then rebuild container.

## 4) Use it

Inside container, in any subdirectory of workspace:

```bash
fork
```

Wrapper maps current container path to host path and asks host bridge to execute:

```bash
cd <mapped-host-path> && fork
```

## Notes

- Works when project is bind-mounted from host into devcontainer.
- `fork` wrapper requires current directory under `CTR_WS`.
- For Remote-SSH (real remote machine), use reverse tunnel instead of `host.docker.internal`.

## 5) launchd auto-start on macOS (optional)

Install and start user LaunchAgent:

```bash
FORK_BRIDGE_TOKEN=change-me FORK_BRIDGE_PORT=46666 ./host/install-launchd.sh
```

If you do not want token auth:

```bash
./host/install-launchd.sh
```

This creates and loads:

- `~/Library/LaunchAgents/com.local.fork-bridge.plist`

Useful checks:

```bash
launchctl print gui/$(id -u)/com.local.fork-bridge
tail -f ~/Library/Logs/fork-bridge.out.log
tail -f ~/Library/Logs/fork-bridge.err.log
```

Uninstall:

```bash
./host/uninstall-launchd.sh
```

Reload quickly after config/script changes:

```bash
./host/restart-launchd.sh
```
