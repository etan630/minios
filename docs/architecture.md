# MiniOS — Architecture

This is the living design record for MiniOS. Update it as implementation decisions are made; distinguish planned, implemented, and verified functionality. Module 0 now provides a verified assembly entry loop and build/debug workflow. Later subsystems below remain planned unless explicitly recorded as verified.

## Design baseline

| Area | Initial plan |
| --- | --- |
| Goal | Small independent Unix-like teaching OS inspired by xv6 |
| Target | 64-bit RISC-V, QEMU virt machine |
| Host | macOS |
| Language | Freestanding C and RISC-V assembly |
| Build | Make, RISC-V cross-compiler and linker |
| Debugging | QEMU GDB stub and compatible debugger |
| Kernel | Monolithic, initially single-hart |
| Boot | OpenSBI firmware handoff to a supervisor-mode kernel |
| Memory | 4 KiB physical pages, Sv39 virtual memory (later module) |
| Scheduling | Round robin, initially cooperative then preemptive |
| Isolation | User-mode processes with separate address spaces and system calls |
| I/O | UART console, PLIC and VirtIO block device (incrementally) |
| Filesystem | Small persistent inode-based design |
| User space | ELF executables, minimal runtime, init and shell |

Confirm concrete firmware behavior, supported ISA/ABI, toolchain choice, memory map, hardware addresses, and timer mechanism in the relevant module. Do not treat values from xv6 as automatically correct for MiniOS.

## Intended repository layout

Only create directories and files as needed; actual repository contents take precedence.

```text
MiniOS/
├── AGENTS.md
├── README.md
├── Makefile
├── linker.ld
├── docs/
│   ├── roadmap.md
│   └── architecture.md
├── kernel/
│   ├── arch/riscv/    # Entry, traps, context switching
│   ├── mm/            # Physical and virtual memory
│   ├── proc/          # Tasks, processes, scheduling
│   ├── drivers/       # Console, interrupts, block I/O
│   ├── fs/            # Filesystem and file interfaces
│   ├── lib/           # Freestanding utility routines
│   ├── include/       # Kernel headers as appropriate
│   ├── main.c
│   ├── trap.c
│   └── syscall.c
├── user/              # Runtime, init, shell, utilities
├── tools/             # Host-side tools such as mkfs
└── tests/             # Kernel and integration tests
```

## Subsystem design and invariants

Maintain these as implementation develops:

- **Boot:** record entry address, privilege mode, firmware contract, initial register state, stack and linker symbols.
- **Memory:** document reserved regions, allocator ownership rules, page alignment, address mappings, permissions, and TLB invalidation rules.
- **Traps:** document trap-frame layout, saved registers, interrupt behavior, and transitions between kernel and user modes.
- **Processes:** define task states, context layouts, stack ownership, lifecycle rules, scheduler invariants and syscall ABI.
- **Concurrency:** identify protected shared state, lock ownership, ordering, and interrupt constraints.
- **Devices:** record discovered memory-mapped registers, interrupt routing and driver interfaces.
- **Filesystem:** define the disk layout, allocation rules, buffer ownership, file descriptor semantics and persistence guarantees.
- **User space:** record executable format, initial stack/arguments, calling conventions and supported programs.

## Design decisions

| Decision | Rationale | Status |
| --- | --- | --- |
| RISC-V rather than x86 | Straightforward educational ISA; aligns with xv6-riscv concepts | Course baseline |
| QEMU rather than physical hardware | Repeatable development and debugging | Course baseline |
| Freestanding C with minimal assembly | Direct control of kernel mechanisms while keeping code understandable | Course baseline |
| OpenSBI handoff | Use QEMU default firmware to enter the kernel in supervisor mode | Verified to assembly entry in Module 0 |
| Single hart before multicore | Establish correct boot, scheduling, and memory mechanisms before adding concurrency | Single-hart configuration verified in Module 0 |
| Independent implementation | Use xv6 for conceptual reference without wholesale copying | Course baseline |

For meaningful implementation decisions, append the date, module, decision, alternatives or tradeoff, and relevant code/tests. Avoid recording guesses as verified facts.

## Module 0 decisions

- **2026-12-26 — Native macOS tools:** Homebrew RISC-V GCC/Binutils, GDB,
  QEMU, and GNU Make. A container is not required for the current workflow.
- **ISA/ABI:** `rv64imac` and `lp64` for the assembly image. No floating-point
  kernel state or C runtime is implemented.
- **Image placement:** `linker.ld` puts `.text.entry` first at physical and
  virtual address `0x80200000`; `ENTRY(_start)` sets the ELF entry point.
  QEMU `virt` RAM starts at `0x80000000`; with `-m 128M`, its exclusive end is
  `0x88000000`. The selected OpenSBI protects `0x80000000`–`0x8005ffff`.
  The kernel placement is configuration-specific, not an ISA requirement.
- **Boot:** QEMU loads `build/kernel.elf` with `-kernel` and uses `-bios default`.
  OpenSBI reports the next address as `0x80200000` and the next mode as S-mode.
  `_start` only jumps to itself; it requires no initialized stack and does not
  modify incoming argument registers. Register values and the complete C
  handoff contract remain to be established in Module 1.
- **Linker scope:** the script currently describes a code-only image; explicit
  data, BSS, and stack layout must be added as those components are introduced.
- **Debugging:** `make debug` pauses at reset and opens the QEMU GDB stub on
  `127.0.0.1:1234`; `make gdb` loads symbols and connects from another terminal.
  `make run` starts execution immediately. See the README for exact commands.

## Current implementation and verification

- Completed modules: Module 0.
- Verified tools: GCC 16.2.0 targeting `riscv64-elf`, Binutils 2.47, QEMU
  11.1.1, and GDB with `riscv:rv64` support. Bundled OpenSBI reports v1.8.1.
- `make clean`, `make`, and `make inspect` succeeded. The image is ELF64,
  little-endian, type EXEC, machine RISC-V, with an executable LOAD segment
  and entry point at `0x80200000`.
- A second `make` reports nothing to build.
- The learner verified the documented debugger workflow. Review repeated
  `make debug` with a batch GDB client: the hardware breakpoint reached
  `_start` at `0x80200000`, and a single instruction step preserved PC.
- Known limitations: no initialized stack, C entry point, kernel console,
  traps, allocator, or user mode. The current image is only an assembly loop.
- Next module: establish a safe initial stack and verified C kernel entry;
  extend the linker layout and build rules as needed.

See [roadmap.md](roadmap.md) for module acceptance criteria and progress.
