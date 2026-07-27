# RUNBOOK_REVERSE_ENGINEERING

RE VERSION: 1.1  
STATUS AS OF: 2026-07-27T06:42Z

## Scope

Facts, procedures, and validated lessons for ELF static analysis and runtime debugging on `pointa`. Read this module for analysis work; use `RUNBOOK_ENVIRONMENT.md` only when the tool environment itself is relevant.

## Toy target and milestone

- Target: `~/test_elf`, compiled from `~/test_elf.c` with debug information / DWARF (`gcc 14.2.0 -g`). Copy also exists at `~/ghidra_work/test_elf`.
- Behavior: toy secure-login program. `main()` sets `entered_key=123`, compares it with `secret_key=0xAA` (170), and invokes `secret_function()` only when equal.
- `secret_function()` contains a local stack string with the flag; it does not print the flag directly.
- Milestone complete: live gdb debugging extracted `FLAG{AI_DEBUGGER_WORKS_PERFECTLY}`.

## Proven gdb recipe

```bash
gdb -q -batch \
  -ex "break *0x00005555555551fa" \
  -ex "run" \
  -ex "set variable *(int*)(\$rbp-8) = 0xaa" \
  -ex "break secret_function" \
  -ex "continue" \
  -ex "next" \
  -ex "print flag" \
  -ex "x/s flag" \
  ./test_elf
```

If the absolute-looking breakpoint misses after a binary/toolchain change, use `break *main+69` and rederive with `disassemble main`.

## Critical validated lesson

Ghidra's decompiled C for `main()` was misleading and was previously misread as if GCC had dead-code-eliminated the `secret_function()` call. This is false. Live `gdb disassemble main` confirmed the compiled ELF contains the real `cmp` / `jne` branch and `call secret_function`. The reason plain `./test_elf` does not enter it is simply `123 != 170`.

**Rule:** never make a control-flow reachability claim from Ghidra decompiled C alone. Cross-check raw Ghidra disassembly or `gdb disassemble`.

## Ghidra analysis procedures

- `DecompileScript.java` in `~/ghidra_work/` uses `DecompInterface` to print clean C for `main` and `secret_function`.
- Java GhidraScript is the supported post-script method in this image; see Environment module for the Jython limitation.
- For a real binary, retain the Ghidra project instead of passing `-deleteProject`; provide `.gpr` and `.rep/` to the user for desktop Ghidra review.
- Manual GUI corrections persist in the same project and should be retained for future AI work.

## chkAuth analysis checkpoint

A separate, neutral continuation protocol is stored in `PROTOCOL_CHKAUTH.md` (**v1.1**). It records the target hash, function map, runtime dependencies, confirmed RSA-verification facts, persistent Ghidra project/artifact paths, known unknowns, and the safe next static-analysis step. Read it only for the `chkAuth` recovery/transfer investigation.

## Next research directions

1. Continue static mapping of `chkAuth` RSA post-processing and MAC-data flow using `PROTOCOL_CHKAUTH.md`.
2. Analyze a real unknown or more complex ELF; `test_elf` was a warm-up.
3. Turn the gdb technique into a reusable harness, only after defining safe target-specific parameters.
4. Export/raw-review Ghidra disassembly as a routine trust cross-check.
