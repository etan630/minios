# MiniOS — Architecture

This is the living design record for MiniOS. Update it as implementation decisions are made; distinguish planned, implemented, and verified functionality. The initial repository inspection found no implementation, so the following is a proposed baseline, not a description of a working kernel.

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
| OpenSBI handoff | Focus on kernel construction rather than firmware implementation; verify chosen configuration | Planned |
| Single hart before multicore | Establish correct boot, scheduling, and memory mechanisms before adding concurrency | Planned |
| Independent implementation | Use xv6 for conceptual reference without wholesale copying | Course baseline |

For meaningful implementation decisions, append the date, module, decision, alternatives or tradeoff, and relevant code/tests. Avoid recording guesses as verified facts.

## Current implementation and verification

- Completed modules: none verified.
- Build and run commands: establish in Module 0.
- Memory map and kernel entry address: TBD after inspecting the chosen QEMU/firmware configuration.
- Interfaces and invariants: TBD as components are implemented.
- Verified tests: none.
- Known limitations: kernel implementation has not started.

See [roadmap.md](roadmap.md) for module acceptance criteria and progress.
