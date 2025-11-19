/*
 * This is a small demo of the NetX Duo HTTP server.
 *
 * This demo creates a simulated network environment using the NetX Duo
 * RAM driver. It sets up an IP instance, enables TCP and HTTP, and
 * starts a simple web server. The server responds to all requests
 * with a basic "Hello, World!" page.
 */

#include "tx_api.h"
#include "nx_api.h"
#include "nxd_http_server.h"

#define DEMO_STACK_SIZE         4096
#define SERVER_STACK_SIZE       4096
#define IP_STACK_SIZE           2048
#define PACKET_POOL_SIZE        (1536 * 10) /* 10 packets */

/* Define the ThreadX and NetX object control blocks. */
TX_THREAD           app_thread;
NX_PACKET_POOL      packet_pool;
NX_IP               ip_0;
NX_HTTP_SERVER      http_server;

/* Define memory buffers. */
UCHAR pool_memory[PACKET_POOL_SIZE];

/* Define the prototype for the startup thread. */
void app_thread_entry(ULONG thread_input);

/* Define the RAM driver entry point. This is a simulated network driver. */
VOID _nx_ram_network_driver(struct NX_IP_DRIVER_STRUCT *driver_req_ptr);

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

    /* Initialize the NetX system. */
    nx_system_initialize();

    /* Create a packet pool. */
    nx_packet_pool_create(&packet_pool, "NetX Main Packet Pool", 1536,
                          pool_memory, PACKET_POOL_SIZE);

    /* Create an IP instance. */
    nx_ip_create(&ip_0, "NetX IP Instance 0", IP_ADDRESS(192, 168, 1, 10),
                 0xFFFFFF00UL, &packet_pool, _nx_ram_network_driver,
                 pointer, IP_STACK_SIZE, 1);
    pointer = pointer + IP_STACK_SIZE;

    /* Enable ARP and TCP for our IP instance. */
    nx_arp_enable(&ip_0, (void *)pointer, 1024);
    pointer = pointer + 1024;
    nx_tcp_enable(&ip_0);
}

/* This is the callback function for HTTP server requests. */
UINT http_request_callback(NX_HTTP_SERVER *server_ptr, UINT request_type,
                           CHAR *resource, NX_PACKET *packet_ptr)
{
    CHAR response[] = "<html><body><h1>Hello, World!</h1></body></html>";
    nx_packet_data_append(packet_ptr, response, sizeof(response) - 1,
                          server_ptr->nx_http_server_packet_pool_ptr, TX_WAIT_FOREVER);
    nx_http_server_callback_completed(server_ptr, packet_ptr);
    return NX_SUCCESS;
}

/* Define the application's startup thread. */
void app_thread_entry(ULONG thread_input)
{
    UINT status;
    CHAR *pointer;

    printf("--- [app] NetX Duo HTTP Server Example ---\n");

    /* Get a pointer to the server stack memory. */
    pointer = tx_thread_stack_start_get(tx_thread_identify()) + DEMO_STACK_SIZE - SERVER_STACK_SIZE;

    /* Create the HTTP server. */
    status = nx_http_server_create(&http_server, "My HTTP Server", &ip_0,
                                   80, pointer, SERVER_STACK_SIZE, &packet_pool,
                                   NX_NULL, http_request_callback);
    if (status)
    {
        printf("--- [app] HTTP Server create failed, status: 0x%x\n", status);
        return;
    }

    /* Start the HTTP server. */
    status = nx_http_server_start(&http_server);
    if (status)
    {
        printf("--- [app] HTTP Server start failed, status: 0x%x\n", status);
        return;
    }

    printf("--- [app] HTTP Server started successfully.\n");
    printf("--- [app] Listening on http://192.168.1.10\n");

    /* The server runs in its own thread. This thread can now sleep. */
    while(1)
    {
        tx_thread_sleep(100);
    }
}
