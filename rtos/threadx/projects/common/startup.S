/*
 * Generic ARM Cortex-M Startup File
 */
    .syntax unified
    .arch armv7-m

    .section .isr_vector, "a", %progbits
    .type g_pfnVectors, %object
    .size g_pfnVectors, . - g_pfnVectors

g_pfnVectors:
    .word _stack_top            /* Top of Stack */
    .word _start                /* Reset Handler */
    .word NMI_Handler           /* NMI Handler */
    .word HardFault_Handler     /* Hard Fault Handler */
    .word MemManage_Handler     /* MPU Fault Handler */
    .word BusFault_Handler      /* Bus Fault Handler */
    .word UsageFault_Handler    /* Usage Fault Handler */
    .word 0                     /* Reserved */
    .word 0                     /* Reserved */
    .word 0                     /* Reserved */
    .word 0                     /* Reserved */
    .word SVC_Handler           /* SVCall Handler */
    .word DebugMon_Handler      /* Debug Monitor Handler */
    .word 0                     /* Reserved */
    .word PendSV_Handler        /* PendSV Handler */
    .word SysTick_Handler       /* SysTick Handler */

    /* Add other interrupt handlers here if needed */

/* Reset Handler */
    .section .text.Reset_Handler
    .type _start, %function
_start:
    /* Set up the stack pointer */
    ldr r0, =_stack_top
    mov sp, r0

    /* Copy .data section from FLASH to RAM */
    ldr r1, =_etext
    ldr r2, =_sdata
    ldr r3, =_edata
    subs r3, r3, r2
    ble .L_load_data_done
.L_load_data_loop:
    ldrb r0, [r1], #1
    strb r0, [r2], #1
    subs r3, r3, #1
    bne .L_load_data_loop
.L_load_data_done:

    /* Zero out the .bss section */
    ldr r1, =_sbss
    ldr r2, =_ebss
    subs r2, r2, r1
    ble .L_zero_bss_done
    movs r0, #0
.L_zero_bss_loop:
    strb r0, [r1], #1
    subs r2, r2, #1
    bne .L_zero_bss_loop
.L_zero_bss_done:

    /* Call the C entry point */
    bl main

    /* Should never return */
    b .

/* Default exception handlers */
    .weak NMI_Handler
    .type NMI_Handler, %function
NMI_Handler:
    b .

    .weak HardFault_Handler
    .type HardFault_Handler, %function
HardFault_Handler:
    b .

    .weak MemManage_Handler
    .type MemManage_Handler, %function
MemManage_Handler:
    b .

    .weak BusFault_Handler
    .type BusFault_Handler, %function
BusFault_Handler:
    b .

    .weak UsageFault_Handler
    .type UsageFault_Handler, %function
UsageFault_Handler:
    b .

    .weak SVC_Handler
    .type SVC_Handler, %function
SVC_Handler:
    b .

    .weak DebugMon_Handler
    .type DebugMon_Handler, %function
DebugMon_Handler:
    b .

    /* ThreadX requires PendSV_Handler and SysTick_Handler */
    .weak PendSV_Handler
    .type PendSV_Handler, %function
PendSV_Handler:
    b .

    .weak SysTick_Handler
    .type SysTick_Handler, %function
SysTick_Handler:
    b .
