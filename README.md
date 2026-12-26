# MiniOS

An independent educational Unix-like operating system targeting 64-bit RISC-V
on QEMU. Module 0 provides a loadable assembly entry loop and a reproducible
native macOS build and debugging workflow.

## Requirements

Install the native tools with Homebrew:

```sh
brew install riscv64-elf-gcc riscv64-elf-gdb qemu
```

Git and GNU Make must also be available. Verified versions and architecture
decisions are recorded in [docs/architecture.md](docs/architecture.md).

## Build and inspect

Run all commands from the repository root:

```sh
make
make inspect
```

The output is `build/kernel.elf`, an ELF64 little-endian RISC-V executable.
Expect entry point `0x80200000`, an executable `LOAD` segment at that address,
and a jump from `_start` back to itself in the disassembly.

For a clean rebuild:

```sh
make clean
make
```

Running `make` again without changing inputs should report nothing to build.
Generated files live in the ignored `build/` directory.

The default tool prefix is `riscv64-elf-`. For another compatible installation,
override it consistently when invoking Make, for example:

```sh
make CROSS=riscv64-unknown-elf-
```

## Run

```sh
make run
```

QEMU starts one hart with 128 MiB RAM and its default OpenSBI firmware.
OpenSBI prints its banner, then the kernel loops silently. Silence alone
does not verify that execution reached the kernel; use the debugger below.

Exit QEMU by pressing Ctrl-A, releasing the keys, then pressing X.

## Debug

In terminal 1:

```sh
make debug
```

QEMU loads the image and pauses before executing the reset code. An initially
blank terminal is expected. Its GDB server listens on `127.0.0.1:1234`.

In terminal 2, also at the repository root:

```sh
make gdb
```

This opens the ELF in GDB and connects to QEMU. At the GDB prompt:

```gdb
hbreak _start
continue
info registers pc
p/x &_start
x/i $pc
delete breakpoints
si
info registers pc
x/i $pc
```

Expected: the hardware breakpoint stops execution at `_start`, with PC
`0x80200000`. After executing its self-jump with `si`, PC remains at that
address. QEMU loads the ELF through `-kernel`; no GDB `load` command is needed.

To finish:

```gdb
detach
quit
```

Then exit QEMU with Ctrl-A followed by X.

## Troubleshooting

- `missing separator`: Makefile recipe lines must begin with real tabs.
- Tool not found: check the Homebrew installation and shell `PATH`.
- Connection refused: start `make debug` before `make gdb`.
- Port 1234 occupied: stop the earlier session or change the port in both
  Makefile commands.

## Current limitations

The kernel has no initialized stack, C entry point, or console driver. The
linker script currently handles a code-only image. Stack setup and the C
handoff belong to Module 1; kernel console output belongs to Module 2.

See [docs/roadmap.md](docs/roadmap.md) for module acceptance criteria.
