/* rtos/freertos/02-task-management/startup_lm3s.S */
.syntax unified
.cpu cortex-m3
.thumb

.global Reset_Handler
.global _estack

/* Stack Top */
.word 0x20008000 /* Top of 32KB RAM */
.word Reset_Handler
.word NMI_Handler
.word HardFault_Handler
.word MemManage_Handler
.word BusFault_Handler
.word UsageFault_Handler
.word 0
.word 0
.word 0
.word 0
.word SVC_Handler
.word DebugMon_Handler
.word 0
.word PendSV_Handler
.word SysTick_Handler

/* Weak aliases for handlers */
.weak NMI_Handler
.thumb_set NMI_Handler,Default_Handler
.weak HardFault_Handler
.thumb_set HardFault_Handler,Default_Handler
.weak MemManage_Handler
.thumb_set MemManage_Handler,Default_Handler
.weak BusFault_Handler
.thumb_set BusFault_Handler,Default_Handler
.weak UsageFault_Handler
.thumb_set UsageFault_Handler,Default_Handler
.weak SVC_Handler
.thumb_set SVC_Handler,Default_Handler
.weak DebugMon_Handler
.thumb_set DebugMon_Handler,Default_Handler
.weak PendSV_Handler
.thumb_set PendSV_Handler,Default_Handler
.weak SysTick_Handler
.thumb_set SysTick_Handler,Default_Handler

.section .text
.align 2
.thumb_func
Reset_Handler:
  ldr r0, =_estack
  mov sp, r0
  bl main
  b .

.thumb_func
Default_Handler:
  b .

.size Reset_Handler, .-Reset_Handler
.size Default_Handler, .-Default_Handler
