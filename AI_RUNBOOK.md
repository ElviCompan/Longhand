# AI_RUNBOOK

VERSION: 2.2
UPDATED: 2026-07-27T06:42Z
ROLE: Canonical AI entry point for the pointa project. Read this file first; then read exactly one task module unless a cross-module change is required.

## TOKEN-EFFICIENCY PROTOCOL

This project is deliberately modularized to minimize context and credit consumption.

1. Read this index only.
2. Select the single module matching the current task.
3. Do not load unrelated modules, historical material, or all modules by default.
4. Load additional modules only when the task crosses a declared boundary or a required fact is absent.
5. Keep updates dense, replace stale facts in place, and avoid narrative logs.

## TASK ROUTING

| Task signal | Load only |
|---|---|
| Connect, SSH, Cloudflare, Rentry, tunnel, endpoint, connection failure | `pointa-connect/RUNBOOK_CONNECTIVITY.md` |
| Packages, Docker, Ghidra installation, gdb installation, services, VM paths, boot/environment | `pointa-environment/RUNBOOK_ENVIRONMENT.md` |
| ELF, binary, Ghidra analysis, decompilation, gdb debugging, flags, disassembly | `pointa-re/RUNBOOK_REVERSE_ENGINEERING.md`; if the target is `chkAuth`, then also load `pointa-re/PROTOCOL_CHKAUTH.md` |
| Architecture-wide, storage, backup, module-map or cross-module change | this file plus only the affected modules |

## CURRENT STATE

- Connectivity: `pointa-connect` v1.0. Full route Rentry → Cloudflare Quick Tunnel → local proxy → SSH key → `pointa` passed after VM reboot.
- Environment: `pointa-environment/RUNBOOK_ENVIRONMENT.md` v1.0.
- Reverse engineering: `pointa-re/RUNBOOK_REVERSE_ENGINEERING.md` v1.1. Toy ELF milestone completed; next work is a real/unknown target or a reusable harness.
- Active focused case: `pointa-re/PROTOCOL_CHKAUTH.md` v1.1. `chkAuth` has a persistent Ghidra project and tool-artifact set at `~/Ghidra_storage/chkAuth_analysis/`; resume from those artifacts, do not re-import the binary or recreate evidence by default.
- GitHub mirror: `https://github.com/ElviCompan/Longhand`.
- VM local package: `~/pointa-runbooks/`; compatibility copy of this index: `~/AI_RUNBOOK.md`.

## UPDATE + STORAGE PROTOCOL

- Before action: read this index + the selected module.
- After a significant fact, tool, access, architecture, milestone, or procedure change: update only the affected module, its version, and timestamp.
- Update this index only for module routing, cross-module state, storage, or architecture changes.
- Canonical storage: Workspace Memory.
- Required mirrors: GitHub repository and VM local package. Keep the same current module set in all three places.
- User-owned exported archive: after major milestones or on request.
- Never store VM passwords, private SSH keys, Rentry edit codes, API keys, or other secrets in Workspace Memory, GitHub, VM runbooks, or exports.
