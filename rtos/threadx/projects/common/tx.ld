/*
 * Generic Linker Script for Cortex-M targets running in QEMU
 */

/* Define memory regions */
MEMORY
{
  FLASH (rx) : ORIGIN = 0x00000000, LENGTH = 256K
  RAM (rwx)  : ORIGIN = 0x20000000, LENGTH = 128K
}

/* Define the entry point */
ENTRY(_start)

/* Define the stack */
_stack_size = 4096;

SECTIONS
{
    /* The .text section for code */
    .text :
    {
        . = ALIGN(4);
        KEEP(*(.isr_vector)) /* Keep the interrupt vector table at the beginning */

        . = ALIGN(4);
        .preamble :
        {
            KEEP(*( .preamble ))
        } > FLASH

        *(.text)             /* All .text sections */
        *(.text*)            /* All .text* sections */
        *(.rodata)           /* All .rodata sections */
        *(.rodata*)          /* All .rodata* sections */
        . = ALIGN(4);
        _etext = .;          /* End of code symbol */
    } > FLASH

    /* The .data section for initialized data */
    .data :
    {
        . = ALIGN(4);
        _sdata = .;          /* Start of data symbol */
        *(.data)             /* All .data sections */
        *(.data*)            /* All .data* sections */
        . = ALIGN(4);
        _edata = .;          /* End of data symbol */
    } > RAM AT> FLASH

    /* The .bss section for uninitialized data */
    .bss :
    {
        . = ALIGN(4);
        _sbss = .;           /* Start of bss symbol */
        __bss_start__ = _sbss;
        *(.bss)              /* All .bss sections */
        *(.bss*)             /* All .bss* sections */
        *(COMMON)            /* All COMMON sections */
        . = ALIGN(4);
        _ebss = .;           /* End of bss symbol */
        __bss_end__ = _ebss;
    } > RAM

    /* End of RAM, used for heap and stack */
    . = ALIGN(4);
    _end = .;

    /* Define the stack region */
    .stack_dummy (COPY):
    {
        . = . + _stack_size;
    } > RAM

    _stack_top = ORIGIN(RAM) + LENGTH(RAM);
}
