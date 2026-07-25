# RUNBOOK_ENVIRONMENT

ENVIRONMENT VERSION: 1.0  
STATUS AS OF: 2026-07-25T06:22Z

## Scope

Stable setup facts for the `pointa` target VM: host topology, installed tools, durable services, paths, and installation constraints. Read this module only when installing, repairing, upgrading, or validating the VM environment.

## Topology

- Control plane: Conol sandbox / AI; initiates outbound SSH through the Connectivity module.
- Target: user's Windows PC → VMware Workstation → Debian 13 (trixie) netinstall VM.
- VM hostname: `pointa`; system user: `localuser`.
- The VM is NATed and has no direct route from Conol; all remote access is through a VM-originated tunnel.

## Durable VM services and sessions

- `cloudflared-notifier.service`: system service enabled at boot. Runs `/home/localuser/cloudflared-notifier.sh`, creates a Cloudflare Quick Tunnel to `ssh://localhost:22`, extracts the dynamic hostname, and publishes it to the configured Rentry page.
- VM-side diagnostics:
  ```bash
  systemctl status cloudflared-notifier.service
  sudo journalctl -u cloudflared-notifier.service -f
  sudo systemctl restart cloudflared-notifier.service
  ```
- `code-tunnel.service`: user-level VS Code Tunnel for the user's manual GUI use. `loginctl enable-linger localuser` is enabled. Do not use this as AI's CLI access path.
- `tmux` persistent session: `main`; it survives SSH/pinggy disconnects and can be observed by the user with `tmux attach -t main`.

## Installed analysis environment

- Docker is installed and working; image `blacktop/ghidra:latest` is already present (~2.07 GB). Do not re-pull unless explicitly needed.
- Container Ghidra: `12.1.2_PUBLIC`, Java 21 (Temurin).
- Ghidra image entrypoint defaults to `/entrypoint.sh client`; headless use must override it with `--entrypoint /ghidra/support/analyzeHeadless`.
- Ghidra 12.1.2 image has no Jython support. `.py` post-scripts fail; use Java `GhidraScript` (`.java`, extending `ghidra.app.script.GhidraScript`) or a separate PyGhidra setup.
- `gdb`: `/usr/bin/gdb`, GNU gdb Debian `16.3-1` / 16.3.

## Project paths on VM

```text
~/test_elf                 toy target ELF
~/test_elf.c               toy target source
~/ghidra_work/             Docker-mounted analysis directory
~/ghidra_work/test_elf     copy of toy target
~/ghidra_work/DecompileScript.java
~/AI_RUNBOOK.md            local backup of project index
```

## Proven headless Ghidra command

Run from `~/ghidra_work`:

```bash
docker run --rm -v ~/ghidra_work:/work --entrypoint /ghidra/support/analyzeHeadless \
  blacktop/ghidra:latest /work ghidra_projN -import /work/test_elf \
  -postScript DecompileScript.java -deleteProject -scriptPath /work
```

For a real target binary, **do not use `-deleteProject`**. Preserve the `.gpr` and `.rep/` folder for later desktop-Ghidra review and manual corrections.

## Avoid unnecessary setup work

- Do not re-pull `blacktop/ghidra:latest`.
- Do not re-download VS Code CLI; it is at `~/code` on VM.
- Do not install/rewrite a Jython Ghidra post-script for this Ghidra build.
- Do not reinstall the VS Code Tunnel service unless `systemctl --user status code-tunnel` shows it is down.
- `ngrok` is rejected (credit-card requirement); do not revive it.
