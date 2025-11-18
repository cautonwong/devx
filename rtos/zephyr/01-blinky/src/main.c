// rtos/zephyr/01-blinky/src/main.c
#include <zephyr/kernel.h>
#include <zephyr/sys/printk.h>

void main(void)
{
	while (1) {
		printk("Hello World from Zephyr! %s\n", CONFIG_BOARD);
		k_msleep(1000);
	}
}

