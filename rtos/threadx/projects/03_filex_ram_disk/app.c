/*
 * This is a small demo of the FileX RAM disk.
 *
 * This demo initializes FileX, sets up a 32KB RAM disk, formats it,
 * and then performs basic file I/O:
 *   1. Opens a new file called "test.txt".
 *   2. Writes the string "Hello, FileX!" to the file.
 *   3. Seeks back to the beginning of the file.
 *   4. Reads the content back into a buffer.
 *   5. Prints the content to the console.
 *   6. Closes the file.
 */

#include "tx_api.h"
#include "fx_api.h"

#define DEMO_STACK_SIZE         4096
#define RAM_DISK_SIZE           32768

/* Define the ThreadX and FileX object control blocks. */
TX_THREAD           app_thread;
FX_MEDIA            ram_disk;

/* Define memory buffers. */
UCHAR ram_disk_memory[RAM_DISK_SIZE];
UCHAR media_memory[512]; /* Buffer for the FileX driver */

/* Define the prototype for the startup thread. */
void app_thread_entry(ULONG thread_input);

/* Define the RAM disk driver entry point. */
VOID _fx_ram_driver(FX_MEDIA *media_ptr);

/* Define main entry point. */
int main()
{
    /* Enter the ThreadX kernel. */
    tx_kernel_enter();
    return 0;
}

/* Define what the initial system does. */
void tx_application_define(void *first_unused_memory)
{
    CHAR *pointer;

    /* Setup a pointer for stacking unused memory. */
    pointer = (CHAR *)first_unused_memory;

    /* Create the main application thread. */
    tx_thread_create(&app_thread, "app thread", app_thread_entry, 0,
                     pointer, DEMO_STACK_SIZE,
                     1, 1, TX_NO_TIME_SLICE, TX_AUTO_START);
    pointer = pointer + DEMO_STACK_SIZE;

    /* Initialize the FileX system. */
    fx_system_initialize();
}

/* Define the application's startup thread. */
void app_thread_entry(ULONG thread_input)
{
    UINT status;
    FX_FILE my_file;
    CHAR read_buffer[32] = {0};
    ULONG bytes_read;

    printf("--- [app] FileX RAM Disk Example ---\n");

    /* Format the RAM disk as a FAT12 volume. */
    status = fx_media_format(&ram_disk,
                             _fx_ram_driver,         /* Driver entry */
                             ram_disk_memory,        /* RAM disk memory pointer */
                             media_memory,           /* Media buffer */
                             sizeof(media_memory),   /* Media buffer size */
                             "MY_RAM_DISK",          /* Volume Name */
                             1,                      /* Number of FATs */
                             32,                     /* Directory Entries */
                             0,                      /* Hidden sectors */
                             RAM_DISK_SIZE / 512,    /* Total sectors */
                             512,                    /* Sector size */
                             1,                      /* Sectors per cluster */
                             1,                      /* Heads */
                             1);                     /* Sectors per track */

    if (status != FX_SUCCESS)
    {
        printf("--- [app] fx_media_format failed, status: 0x%x\n", status);
        return;
    }

    /* Open the RAM disk. */
    status = fx_media_open(&ram_disk, "RAM DISK", _fx_ram_driver, ram_disk_memory, media_memory, sizeof(media_memory));
    if (status != FX_SUCCESS)
    {
        printf("--- [app] fx_media_open failed, status: 0x%x\n", status);
        return;
    }
    printf("--- [app] RAM Disk opened successfully.\n");

    /* Create a file. */
    status = fx_file_create(&ram_disk, "test.txt");
    if (status != FX_SUCCESS && status != FX_ALREADY_CREATED)
    {
        printf("--- [app] fx_file_create failed, status: 0x%x\n", status);
        fx_media_close(&ram_disk);
        return;
    }

    /* Open the file for writing. */
    status = fx_file_open(&ram_disk, &my_file, "test.txt", FX_OPEN_FOR_WRITE);
    if (status != FX_SUCCESS)
    {
        printf("--- [app] fx_file_open (write) failed, status: 0x%x\n", status);
        fx_media_close(&ram_disk);
        return;
    }
    printf("--- [app] File 'test.txt' opened for writing.\n");

    /* Write a string to the file. */
    status = fx_file_write(&my_file, "Hello, FileX!", sizeof("Hello, FileX!") - 1);
    if (status != FX_SUCCESS)
    {
        printf("--- [app] fx_file_write failed, status: 0x%x\n", status);
        fx_file_close(&my_file);
        fx_media_close(&ram_disk);
        return;
    }
    printf("--- [app] Wrote 'Hello, FileX!' to file.\n");
    fx_file_close(&my_file);

    /* Open the file for reading. */
    status = fx_file_open(&ram_disk, &my_file, "test.txt", FX_OPEN_FOR_READ);
    if (status != FX_SUCCESS)
    {
        printf("--- [app] fx_file_open (read) failed, status: 0x%x\n", status);
        fx_media_close(&ram_disk);
        return;
    }

    /* Read the file content. */
    status = fx_file_read(&my_file, read_buffer, sizeof(read_buffer), &bytes_read);
    if (status != FX_SUCCESS)
    {
        printf("--- [app] fx_file_read failed, status: 0x%x\n", status);
        fx_file_close(&my_file);
        fx_media_close(&ram_disk);
        return;
    }

    /* Print the result. */
    printf("--- [app] Read from file: '%s'\n", read_buffer);

    /* Close the file and the media. */
    fx_file_close(&my_file);
    fx_media_close(&ram_disk);
    printf("--- [app] File and media closed. Demo finished.\n");

    while(1)
    {
        tx_thread_sleep(100);
    }
}
