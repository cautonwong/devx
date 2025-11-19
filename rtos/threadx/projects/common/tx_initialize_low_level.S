/**************************************************************************/
/*                                                                        */
/*  FUNCTION                                               RELEASE        */
/*                                                                        */
/*    _tx_initialize_low_level                          Cortex-M/GNU      */
/*                                                           6.1          */
/*  AUTHOR                                                                */
/*                                                                        */
/*    William E. Lamie, Microsoft Corporation                             */
/*                                                                        */
/*  DESCRIPTION                                                           */
/*                                                                        */
/*    This function is responsible for performing the low-level            */
/*    initialization for the ThreadX kernel. This is the first ThreadX    */
/*    function called from the application's main() function.             */
/*                                                                        */
/*  INPUT                                                                 */
/*                                                                        */
/*    None                                                                */
/*                                                                        */
/*  OUTPUT                                                                */
/*                                                                        */
/*    None                                                                */
/*                                                                        */
/*  CALLS                                                                 */
/*                                                                        */
/*    None                                                                */
/*                                                                        */
/*  CALLED BY                                                             */
/*                                                                        */
/*    main                      Application's main function               */
/*                                                                        */
/*  RELEASE HISTORY                                                       */
/*                                                                        */
/*    DATE              NAME                      DESCRIPTION             */
/*                                                                        */
/*  09-30-2020     William E. Lamie         Initial Version 6.1           */
/*                                                                        */
/**************************************************************************/
    .syntax unified
    .arch   armv7-m

    .section .text
    .thumb
    .thumb_func

    .global  _tx_initialize_low_level
    .global  _tx_thread_system_stack_ptr
    .global  _tx_initialize_unused_memory

    .global  SysTick_Handler
    .global  PendSV_Handler
    .global  SVC_Handler

    .equ     SYSTICK_CSR,        0xE000E010
    .equ     SYSTICK_RVR,        0xE000E014
    .equ     SYSTICK_CVR,        0xE000E018
    .equ     SCB_ICSR,           0xE000ED04
    .equ     SCB_SHP,            0xE000ED18

    .extern  _tx_thread_context_save
    .extern  _tx_thread_context_restore
    .extern  _tx_timer_interrupt

    .extern  g_pfnVectors


_tx_initialize_low_level:
    /* Set base of available memory to end of non-initialized RAM area.  */
    ldr     r0, =_end
    ldr     r1, =_tx_initialize_unused_memory
    str     r0, [r1, #0]

    /* Set the system stack pointer. The main stack is used as the system stack. */
    ldr     r0, =_stack_top
    ldr     r1, =_tx_thread_system_stack_ptr
    str     r0, [r1, #0]

    /* Configure SysTick for a 100Hz interrupt, assuming a 12MHz clock. */
    ldr     r0, =SYSTICK_RVR
    ldr     r1, =120000  /* (12MHz / 100Hz) - 1 = 119999 */
    str     r1, [r0]

    /* Start SysTick timer. */
    ldr     r0, =SYSTICK_CSR
    ldr     r1, =0x7  /* Enable, TickInt, Use Processor Clock */
    str     r1, [r0]

    /* Set PendSV and SysTick to the lowest interrupt priority. */
    ldr     r0, =SCB_SHP
    ldr     r1, =0xE0F0000 /* SVC=0, PendSV=14, SysTick=15 */
    str     r1, [r0]

    /* Return to caller. */
    bx      lr


SysTick_Handler:
    /* Call the ThreadX timer interrupt processing.  */
    push    {lr}
    bl      _tx_timer_interrupt
    pop     {lr}
    bx      lr


PendSV_Handler:
    /* Save the context of the current thread.  */
    mrs     r0, psp
    stmdb   r0!, {r4-r11, lr}

    /* Check if we are saving a basic frame or an extended frame.  */
    tst     lr, #0x10
    it      eq
    vstmdbeq r0!, {s16-s31}

    /* Save the new stack pointer.  */
    ldr     r1, =_tx_thread_current_ptr
    ldr     r1, [r1]
    str     r0, [r1, #4]

    /* Call the context restore function.  */
    bl      _tx_thread_context_restore

    /* Restore the context of the next thread.  */
    ldr     r0, =_tx_thread_current_ptr
    ldr     r0, [r0]
    ldr     r0, [r0, #4]

    /* Check if we are restoring a basic frame or an extended frame.  */
    tst     r0, #0x10
    it      eq
    vldmiaeq r0!, {s16-s31}

    /* Restore the registers.  */
    ldmia   r0!, {r4-r11, lr}
    msr     psp, r0
    bx      lr


SVC_Handler:
    /* The SVC handler is used to start the first thread. */
    ldr     r0, =_tx_thread_current_ptr
    ldr     r0, [r0]
    ldr     r0, [r0, #4]
    msr     psp, r0
    mov     r0, #2
    msr     control, r0
    pop     {r0-r3, r12, lr}
    pop     {pc}
