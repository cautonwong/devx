/*
 * This is a small demo of a ThreadX module.
 *
 * This code is compiled as a separate, relocatable binary. The main
 * application loads this module into memory and starts it. This module
 * then creates its own thread, prints a message, and exits.
 */

#include "tx_api.h"
#include "tx_module_manager.h"

#define MODULE_THREAD_STACK_SIZE 1024

/* Define the control block for the module's thread. */
TX_THREAD module_thread;

/* Define the thread entry function prototype. */
void module_thread_entry(ULONG thread_input);


/*
 * This is the entry point for the module. It is called by the
 * module manager after the module is loaded and started.
 */
void threadx_module_entry(TX_MODULE_INSTANCE *module_instance, VOID *callback_param)
{
    UINT status;
    CHAR *pointer;

    printf("--- [module] Module entered ---\n");

    /* Use memory from the module's own memory pool. */
    pointer = (CHAR *) module_instance->tx_module_instance_memory_start;

    /* Create the module's thread. */
    status = tx_thread_create(&module_thread, "module thread", module_thread_entry, 0,
                              pointer, MODULE_THREAD_STACK_SIZE,
                              16, 16, TX_NO_TIME_SLICE, TX_AUTO_START);

    if (status != TX_SUCCESS)
    {
        printf("--- [module] Failed to create module thread, error: 0x%x\n", status);
    }
    else
    {
        printf("--- [module] Module thread created successfully ---\n");
    }
}


/*
 * The actual work of the module is done in this thread.
 */
void module_thread_entry(ULONG thread_input)
{
    printf("--- [module] Hello from the dynamically loaded module! ---\n");
    printf("--- [module] Module thread finished. ---\n");

    /* The thread function should not return. */
    tx_thread_terminate(tx_thread_identify());
}
