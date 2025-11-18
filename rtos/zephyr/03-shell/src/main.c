// rtos/zephyr/03-shell/src/main.c
#include <zephyr/kernel.h>
#include <zephyr/shell/shell.h>
#include <stdlib.h>

static int cmd_hello(const struct shell *sh, size_t argc, char **argv)
{
	ARG_UNUSED(argc);
	ARG_UNUSED(argv);
	shell_print(sh, "Hello from a custom Zephyr shell command!");
	return 0;
}

SHELL_CMD_REGISTER(hello, NULL, "Say hello", cmd_hello);

void main(void)
{
	// The shell is automatically started by Zephyr
	printk("Zephyr Shell Example\n");
	printk("Type 'hello' in the shell prompt.\n");
}

