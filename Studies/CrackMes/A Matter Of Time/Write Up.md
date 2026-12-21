## 1. Identify the executable without running it

```bash
file a_matter_of_time.exe

a_matter_of_time.exe: PE32+ executable for MS Windows 6.00 (console), x86-64, 7 sections
```

**`file`** identifies the executable format and usually its architecture.
**PE32**: commonly indicates a 32-bit Windows executable.
**PE32+**: indicates the 64-bit PE format; check the reported architecture too.
**.NET/Mono**: indication suggests managed code, which needs a different approach.
**console**: a console application rather than a typical graphical application.

```bash
sha256sum a_matter_of_time.exe

deae388b0b8f9cbea0303ab3a9fc77dc11989bba069c5e5097df7fde4486912d  a_matter_of_time.exe
```

**`sha256sum`**: records the original file’s fingerprint so you can detect accidental changes.

```bash
objdump -f a_matter_of_time.exe

a_matter_of_time.exe:     file format pei-x86-64
architecture: i386:x86-64, flags 0x0000012f:
HAS_RELOC, EXEC_P, HAS_LINENO, HAS_DEBUG, HAS_LOCALS, D_PAGED
start address 0x0000000140009188
```

**`objdump -f`**: reports architecture and the entry-point address, the initial execution location, **not necessarily the password-checking function**.

**`0x140009188`**: the executable’s entry-point virtual address, **not necessarily `main()`**.
**`HAS_DEBUG`**: don’t assume useful debug symbols exist; that flag alone doesn’t prove it.

## 2. Inspect its imported Libraries

**Why this matters:** imports show which external libraries the executable depends on. They can provide clues about its runtime and which analysis tools are appropriate, but they do not prove what the program actually does.

```bash
objdump -p a_matter_of_time.exe | grep 'DLL Name:'

DLL Name: KERNEL32.dll
DLL Name: ADVAPI32.dll
DLL Name: MSVCP140_ATOMIC_WAIT.dll
DLL Name: MSVCP140.dll
DLL Name: VCRUNTIME140_1.dll
DLL Name: VCRUNTIME140.dll
DLL Name: api-ms-win-crt-heap-l1-1-0.dll
DLL Name: api-ms-win-crt-runtime-l1-1-0.dll
DLL Name: api-ms-win-crt-convert-l1-1-0.dll
DLL Name: api-ms-win-crt-stdio-l1-1-0.dll
DLL Name: api-ms-win-crt-math-l1-1-0.dll
DLL Name: api-ms-win-crt-locale-l1-1-0.dll
```

These imports suggest a **native C++ program using Microsoft’s runtime libraries**:
- **`MSVCP140*`**: C++ standard-library support.
- **`VCRUNTIME140*`**: compiler runtime support.
- **`api-ms-win-crt-*`**: C runtime components: memory, input/output, mathematics, and conversions.
- **`KERNEL32.dll` / `ADVAPI32.dll`**: Windows APIs. Their presence alone doesn’t establish the program’s behavior.

## 3. Import to Ghidra

