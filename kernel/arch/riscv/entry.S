# ax = allocated, executable content
.section .text.entry, "ax", @progbits
.balign 4

# exposes _start to the linker
.globl _start
.type _start, @function
_start:
    j _start
.size _start, . - _start

# object doesn't require an executable stack
.section .note.GNU-stack, "", @progbits
