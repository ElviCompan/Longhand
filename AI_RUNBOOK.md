# AI_RUNBOOK

RUNBOOK VERSION: 2.0  
STATUS AS OF: 2026-07-25T06:22Z
ROLE: compatibility entry point and compact project index. Read this first; then read only the module required by the current task.

## Mission

AI-controlled remote access to the `pointa` Debian VM for ELF reverse engineering with Ghidra and gdb. Repeatable infrastructure work is kept in portable scripts; AI effort is reserved for setup changes, diagnosis, and actual analysis.

## Module map

| Task | Required module |
|---|---|
| Connect / tunnel / SSH diagnosis | `pointa-connect/RUNBOOK_CONNECTIVITY.md` |
| VM software, services, paths, setup | `pointa-environment/RUNBOOK_ENVIRONMENT.md` |
| ELF reverse engineering and gdb/Ghidra analysis | `pointa-re/RUNBOOK_REVERSE_ENGINEERING.md` |
| Overall map and storage rules | `AI_PROJECT_INDEX.md` |

## Current validated facts

- Connectivity package: `pointa-connect` v1.0; route Rentry → Cloudflare Quick Tunnel → local proxy → SSH key → `pointa` was tested successfully after a VM reboot.
- GitHub mirror: `https://github.com/ElviCompan/Longhand/tree/main/pointa-connect`.
- Canonical project memory: this Workspace Memory.
- VM backup: `~/AI_RUNBOOK.md`.

## Mandatory update rule

Update the affected module after every significant technical change. Update this index only when the architecture, module map, or cross-module status changes. Do not store passwords, private keys, Rentry edit codes, or other secrets in Workspace Memory, GitHub, or exports.

## Storage policy

1. Canonical: Workspace Memory.
2. GitHub mirror: connection scripts.
3. VM local backup: `~/AI_RUNBOOK.md`.
4. User-owned downloaded export: after milestones or on request.
