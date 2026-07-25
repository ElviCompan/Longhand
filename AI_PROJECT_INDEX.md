# AI_PROJECT_INDEX

PROJECT INDEX VERSION: 2.0  
STATUS AS OF: 2026-07-25T06:22Z

## Mission

Enable an AI control plane to autonomously access the user's `pointa` Debian VM and perform ELF reverse engineering with Ghidra and gdb, while keeping repeated infrastructure actions scripted and portable.

## Read only the needed module

| Current task | Read first |
|---|---|
| Connect to VM, diagnose tunnel or SSH | `pointa-connect/RUNBOOK_CONNECTIVITY.md` |
| Install, repair, upgrade or inspect VM tools/services | `pointa-environment/RUNBOOK_ENVIRONMENT.md` |
| Analyze/debug an ELF binary | `pointa-re/RUNBOOK_REVERSE_ENGINEERING.md` |
| Need overall orientation | this index, then the relevant module |

## Current module status

- Connectivity package `pointa-connect`: v1.0, tested end-to-end after VM reboot. GitHub mirror: `https://github.com/ElviCompan/Longhand/tree/main/pointa-connect`.
- Environment module: v1.0.
- Reverse-engineering module: v1.0.
- Legacy monolithic filename: `AI_RUNBOOK.md`; it now serves as the entry index for compatibility.

## Canonical storage and backups

1. Canonical project memory: this Workspace Memory.
2. GitHub mirror for connection scripts: `ElviCompan/Longhand/pointa-connect`.
3. Local VM backup: `~/AI_RUNBOOK.md`.
4. User-owned downloaded exports after milestones.

Do not put private SSH keys, VM passwords, Rentry edit codes, or other credentials into Workspace Memory, GitHub, or exported archives.

## Update protocol

- Read the affected module before acting.
- After a significant change, update only the affected module and its version/timestamp.
- Update this index only for architecture, module-map, or status changes.
- Sync the resulting project index/runbook to VM and provide a user export after a major milestone or on request.
