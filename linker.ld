/*
  * Tells linker where to place the compiled code/where execution should begin.
*/

OUTPUT_ARCH(riscv)

/*
  * set ELF entry point
*/
ENTRY(_start)

SECTIONS
{
    /*
      * Start 2 MiB above QEMU virt's RAM base, beyond OpenSBI's
      * reserved region in our verified firmware configuration.
    */
    . = 0x80200000;

    .text : {
        *(.text.entry)
        *(.text .text.*)
    }
}
