// sources/hello_driver/hello.c
#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/init.h>

static int __init hello_init(void)
{
    pr_info("Hello, world from the kernel driver!\n");
    return 0;
}

static void __exit hello_exit(void)
{
    pr_info("Goodbye, world from the kernel driver!\n");
}

module_init(hello_init);
module_exit(hello_exit);

MODULE_LICENSE("GPL");
MODULE_AUTHOR("BSP Boilerplate");
MODULE_DESCRIPTION("A simple hello world kernel module.");

