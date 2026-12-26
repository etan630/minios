# MiniOS — Learning roadmap

Build a small Unix-like operating system incrementally, from first boot through a user-space shell. Each module depends on the working implementation from the preceding modules. Do not mark a module complete until its acceptance criteria have been verified.

**Status:** Module 0 complete; Modules 1–14 not started.

## Phase I — Kernel foundations

### Module 0 — Development environment
- Objectives: cross-compilation, freestanding C, ELF, linker scripts, debugging.
- Deliverables: initialize Git if necessary; install or identify the RISC-V toolchain, QEMU and compatible debugger; establish minimal source layout, Makefile, linker script and build documentation.
- Acceptance: build a RISC-V ELF kernel image, inspect its target and entry point, and load it in QEMU using documented commands.
- Status: Complete.
- Verification: clean Make build, ELF header/program-header inspection, and QEMU/GDB hardware breakpoint at `_start` (`0x80200000`); single-stepping the self-jump preserves PC. Repeated `make` requires no rebuild.
- Handoff: see [architecture.md](architecture.md) and [../README.md](../README.md). Stack initialization and C entry remain for Module 1.

### Module 1 — Bootstrapping
- Objectives: boot protocol, RISC-V assembly, privilege modes, firmware, stack initialization.
- Deliverables: assembly entry point, safe initial stack, C kernel entry; verify the firmware-to-kernel handoff.
- Acceptance: reach the C entry point in QEMU and verify execution using the debugger or an appropriate observable boot signal.
- Status: Not started.

### Module 2 — Kernel utilities and console
- Objectives: MMIO, UART, freestanding runtime, kernel diagnostics.
- Deliverables: polling UART output, minimal formatted logging, panic handling, needed memory/string routines.
- Acceptance: print a deterministic boot message; verify logging and panic behavior without relying on a hosted C library.
- Status: Not started.

### Module 3 — Traps and interrupts
- Objectives: trap causes, CSRs, trap vectors, context preservation, timer interrupts and SBI.
- Deliverables: trap entry/exit, trap frame, dispatcher, exception diagnostics and timer handler.
- Acceptance: identify a deliberately triggered exception and handle periodic timer interrupts with registers restored correctly.
- Status: Not started.

### Module 4 — Physical memory management
- Objectives: memory layout, page alignment, reserved regions, free lists and allocator invariants.
- Deliverables: physical memory initialization, page allocator (`kalloc`/`kfree` or equivalent), allocation tests.
- Acceptance: allocate distinct aligned pages, handle exhaustion safely, free and reuse pages without corrupting reserved memory.
- Status: Not started.

## Phase II — Processes and virtual memory

### Module 5 — Virtual memory
- Objectives: Sv39 translation, permissions, page tables, TLBs, page faults.
- Deliverables: page-table walking, mapping and unmapping, kernel address space, paging initialization.
- Acceptance: boot with paging enabled; verify mapped access and controlled faults for invalid or permission-prohibited accesses.
- Status: Not started.

### Module 6 — Processes and context switching
- Objectives: process/task states, kernel stacks, saved contexts, lifecycle and assembly/C calling conventions.
- Deliverables: task control structures, kernel tasks, context switch routine, initial lifecycle management.
- Acceptance: switch between at least two independent kernel tasks and preserve their execution state.
- Status: Not started.

### Module 7 — CPU scheduling
- Objectives: cooperative and preemptive scheduling, round robin, blocking, waking, fairness.
- Deliverables: scheduler, yield, sleep/wakeup and timer-driven preemption on one hart.
- Acceptance: independent tasks make progress without voluntarily yielding; blocked tasks wake correctly.
- Status: Not started.

### Module 8 — User mode and system calls
- Objectives: isolation, user traps, `ecall`/`sret`, syscall ABI, user pointer validation.
- Deliverables: user address spaces, trap return to user mode, syscall dispatcher, console write, PID, exit, wait, fork and memory growth as appropriate. Use an embedded or otherwise minimal user image before Module 12 provides disk-based execution.
- Acceptance: a user task prints through a syscall, returns safely, and cannot access privileged kernel memory; test implemented process and memory calls.
- Status: Not started.

## Phase III — Kernel services

### Module 9 — Synchronization and concurrency
- Objectives: atomic instructions, spinlocks, sleep locks, interrupt safety, deadlock and multicore execution.
- Deliverables: locking primitives, shared subsystem synchronization, multicore initialization and concurrent tests.
- Acceptance: demonstrate correct shared allocator and process operations under concurrent execution on multiple harts.
- Status: Not started.

### Module 10 — Device drivers
- Objectives: interrupt-driven I/O, PLIC, console buffering, VirtIO and device queues.
- Deliverables: interrupt-driven console input, interrupt controller driver, VirtIO block driver and block I/O tests.
- Acceptance: receive console input and read/write a disposable emulated disk image reliably.
- Status: Not started.

### Module 11 — Filesystem
- Objectives: superblock, inodes, directories, block allocation, file descriptors, buffer cache and crash-consistency tradeoffs.
- Deliverables: documented disk format, host-side mkfs utility, buffer cache, inode and directory management, file descriptors, open/read/write/close/mkdir/unlink or equivalent.
- Acceptance: create, write, close and reopen files; verify directories, invalid operations and persistence after a clean reboot. Document crash-consistency limitations.
- Status: Not started.

### Module 12 — Program loading and execution
- Objectives: ELF segments, address-space replacement, user stack, arguments and initial process.
- Deliverables: validated ELF loader, exec syscall, user startup code and initial user process.
- Acceptance: load an executable from the filesystem, pass arguments, execute in user mode and exit safely; reject invalid executable input.
- Status: Not started.

## Phase IV — User experience and reliability

### Module 13 — Shell and user programs
- Objectives: command parsing, process composition, file descriptors, pipes and redirection.
- Deliverables: interactive shell, pipe/dup syscalls, basic utilities such as ls, cat, echo, mkdir, rm, grep and ps.
- Acceptance: execute programs from the shell, pass arguments, redirect output and compose a working pipeline.
- Status: Not started.

### Module 14 — Testing and project hardening
- Objectives: regression testing, stress testing, debugging and maintainability.
- Deliverables: repeatable QEMU test runner, memory/process/filesystem stress tests, build/test CI where feasible, updated project documentation.
- Acceptance: repeatable clean build and boot, automated tests covering supported functionality, documented known limitations and reproducible development setup.
- Status: Not started.

## Optional extensions

Only after the core milestones work: priority scheduling, multilevel feedback queues, copy-on-write fork, demand paging, filesystem journaling, symbolic links, memory-mapped files, or networking. Choose based on learning goals rather than implementing everything.

## Module handoff

At each completion, record:
- Module status and acceptance checks actually performed.
- Relevant tests and results (including unverified checks).
- Important decisions in [architecture.md](architecture.md).
- Known limitations, unresolved issues, and prerequisites for the next module.
