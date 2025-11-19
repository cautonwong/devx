/*
 * This is a small demo of the ThreadX module manager.
 *
 * The demo application creates a simple thread and then attempts
 * to load a module from a memory buffer. The loaded module
 * will then run and print a message.
 */

#include "tx_api.h"
#include "tx_module_manager.h"

#define DEMO_STACK_SIZE         1024
#define DEMO_MODULE_STACK_SIZE  1024

/* Define the ThreadX object control blocks...  */
TX_THREAD               app_thread;
TX_MODULE_MANAGER       module_manager;

/* Define the memory for the module manager to use. */
#define MODULE_MANAGER_MEMORY_SIZE 8192
UCHAR                   module_manager_memory[MODULE_MANAGER_MEMORY_SIZE];

/* Define the memory for the module to be loaded into. */
#define MODULE_INSTANCE_MEMORY_SIZE 8192
UCHAR                   module_instance_memory[MODULE_INSTANCE_MEMORY_SIZE];
TX_MODULE_INSTANCE      module_instance;

/* Define the prototype for the startup thread.  */
void app_thread_entry(ULONG thread_input);

/* This is a fake buffer for the module binary.
   In a real system, this would be loaded from a filesystem or network. */
extern const UCHAR module_binary[];
extern const UINT module_binary_len;


/* Define main entry point.  */
int main()
{
    /* Enter the ThreadX kernel.  */
    tx_kernel_enter();
    return 0;
}


/* Define what the initial system does.  */
void tx_application_define(void *first_unused_memory)
{
    CHAR *pointer;

    /* Setup a pointer for stacking unused memory.  */
    pointer =  (CHAR *) first_unused_memory;

    /* Create the main application thread.  */
    tx_thread_create(&app_thread, "app thread", app_thread_entry, 0,
            pointer, DEMO_STACK_SIZE,
            1, 1, TX_NO_TIME_SLICE, TX_AUTO_START);
    pointer = pointer + DEMO_STACK_SIZE;

    /* Create the module manager. */
    tx_module_manager_create(&module_manager, "module manager",
                             module_manager_memory, MODULE_MANAGER_MEMORY_SIZE);
}


/* Define the application's startup thread.  */
void app_thread_entry(ULONG thread_input)
{
    UINT status;

    printf("--- [app] Application thread started ---\n");

    /* Load the module from our fake memory buffer. */
    printf("--- [app] Loading module... ---\n");
    status = tx_module_manager_load(&module_manager, &module_instance, "demo module",
                                    (VOID *)module_binary, module_binary_len,
                                    module_instance_memory, MODULE_INSTANCE_MEMORY_SIZE);

    if (status != TX_SUCCESS)
    {
        printf("--- [app] Failed to load module, error: 0x%x ---\n", status);
        return;
    }
    printf("--- [app] Module loaded successfully ---\n");

    /* Start the module. This will call the module's entry function. */
    printf("--- [app] Starting module... ---\n");
    status = tx_module_manager_start(&module_manager, &module_instance);

    if (status != TX_SUCCESS)
    {
        printf("--- [app] Failed to start module, error: 0x%x ---\n", status);
        return;
    }
    printf("--- [app] Module started successfully ---\n");

    /* Now just sleep, letting the module thread run. */
    while(1)
    {
        tx_thread_sleep(100);
    }
}
