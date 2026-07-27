# PROTOCOL_CHKAUTH

VERSION: 1.1  
STATUS: static-analysis checkpoint and persistent Ghidra project established; no recovery, migration, licensing, MAC, USB, or target-system changes were performed.  
PURPOSE: preserve confirmed facts and tool-owned artifacts needed to continue safe analysis of `chkAuth` in a future AI session. Context: investigation of a legacy recovery/transfer path for user-owned equipment. The next AI should analyze and document behavior; do not modify production or replacement hardware unless the user explicitly directs a separately planned action.

## Persistent analysis artifacts and Ghidra state

Primary artifact directory on the analysis VM:

```text
~/Ghidra_storage/chkAuth_analysis/
├── input/      copied inputs and SHA256SUMS
├── static/     tool-generated readelf/nm/strings/objdump evidence
├── scripts/    reproducible static-evidence collection script
├── notes/      concise findings and open questions
├── ghidra/     persistent Ghidra project and scripts
└── exports/    Ghidra function index and analysis log
```

Persistent Ghidra project:

```text
~/Ghidra_storage/chkAuth_analysis/ghidra/chkAuth_analysis.gpr
~/Ghidra_storage/chkAuth_analysis/ghidra/chkAuth_analysis.rep/
```

Project status: imported `input/chkAuth`, auto-analysis completed successfully, and project save succeeded. It was created without `-deleteProject`; subsequent Ghidra sessions should reopen this project rather than import a new copy.

Initial Ghidra annotations were saved on: `main`, `getFkey`, `getmac`, `if_ioctl`, `readKey_USB`, and `featurekey_verify`.

Tool-owned artifacts:

```text
scripts/collect_static_facts.sh
exports/ghidra-function-index.txt
exports/ghidra-headless-initial.log
ghidra/scripts/InitialMarkup.java
ghidra/scripts/ExportFunctionIndex.java
```

`collect_static_facts.sh` regenerates static evidence from copied `input/` files only; it does not execute `chkAuth`. Ghidra log records `Post-analysis succeeded`, `Save succeeded`, and `Import succeeded`.

## Target identity

```text
Path: ~/Ghidra_storage/chkAuth
SHA-256: e7e211b501e716feb4b62d2a0a9e19ade1db02ad65d2687472abcbe0b994eb2c
Type: ELF64 x86-64, dynamically linked, non-PIE EXEC, unstripped, DWARF/debug info present
Entry: 0x401480
Source-name string: chkAuth.cpp
```

## Execution contract

```text
Usage: chkAuth <network-interface>
Observed caller: auto_image_wrapper invokes: /usr/sbin/chkAuth eth0
Success: process exit code 0
Failure: process exit code non-zero (main uses 1 for failed credential acquisition/acceptance)
```

`main` at `0x4023ee` copies `argv[1]` into global `portName` at `0x604980` (20-byte bounded copy), then calls `getFkey(featureKeyBuffer, 256)` up to three times. If `getFkey` ultimately returns non-zero, it prints `You have not entered the proper credentials, EXITING!` and returns 1.

## Confirmed functional map

```text
main                         0x4023ee   CLI/3-attempt loop/exit status
getFkey(char*, int)          0x402074   obtains/parses feature-key input; detailed flow not yet mapped
readKey_USB(char*)           0x401896   USB feature-key path; detailed flow not yet mapped
getmac(char*, char*)         0x40174e   reads physical MAC for named interface
if_ioctl(int, ifreq*)        0x4016c8   ioctl helper used by MAC logic
featurekey_verify(char*)     0x401bf8   structured key + RSA public-key verification
lineScan(...)                0x401aea   delimiter-based tokenization
```

## RSA verification checkpoint

Confirmed OpenSSL APIs: `BN_new`, `BN_hex2bn`, `BN_bn2bin`, `BN_free`, `RSA_new`, `RSA_public_decrypt`, `RSA_free`.

Confirmed flow:

```text
feature-key string → lineScan(input, vector<string>, "-") → hex text/BIGNUM conversion → binary conversion → embedded RSA public modulus + exponent → RSA_public_decrypt → post-decrypt logic not yet mapped
```

One embedded RSA hex constant ends in `10001`, consistent with public exponent 65537. This establishes an embedded public-key verification path, not the complete feature-key schema.

Not yet established: token count/roles, RSA input token, decrypted payload fields, exact acceptance comparison, and whether MAC is in signed payload or compared separately.

## MAC / hardware scope

The only explicit CLI input is the interface name (normally `eth0`). Dedicated `getmac` and `if_ioctl` functions plus strings prove physical-MAC acquisition. Wrapper `hwid`/platform selection is separate and not passed to `chkAuth`; platform is currently confirmed by user as DL380 and is not the active analysis concern.

## Runtime requirements

```text
Interpreter: /lib64/ld-linux-x86-64.so.2
libcrypto.so.6
libstdc++.so.6
libm.so.6
libgcc_s.so.1
libc.so.6
Minimum ABI: GLIBC_2.2.5, GLIBCXX_3.4, CXXABI_1.3, GCC_3.0
```

`libcrypto.so.6` is an old OpenSSL ABI. Modern Debian 13 has OpenSSL 3 / `libcrypto.so.3`; static analysis is fine, but any later dynamic testing needs a deliberately compatible isolated runtime. Do not use ad-hoc incompatible symlinks.

## Safe next analysis step

1. Reopen `ghidra/chkAuth_analysis.gpr`; do not re-import `chkAuth`.
2. Start with `featurekey_verify` at `0x401bf8`; map post-`RSA_public_decrypt`: token indices, length checks, input token, output/padding handling, and comparisons.
3. Trace `getmac` use before/after RSA processing.
4. Update only evidence-backed results with address → operation → input/output → confidence.

Do not perform recovery, re-image, disk transfer, MAC modification, key generation/alteration, or live validation against production/replacement equipment during analysis.
