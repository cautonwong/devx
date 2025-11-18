// rtos/zephyr/02-thread-communication/src/main.c
#include <zephyr/kernel.h>
#include <zephyr/sys/printk.h>

K_MSGQ_DEFINE(my_msgq, sizeof(long), 10, 4);

void producer_thread(void)
{
	long cnt = 0;
	while (1) {
		k_msgq_put(&my_msgq, &cnt, K_NO_WAIT);
		printk("Producer sent: %ld\n", cnt);
		cnt++;
		k_msleep(500);
	}
}

void consumer_thread(void)
{
	long received_data;
	while (1) {
		k_msgq_get(&my_msgq, &received_data, K_FOREVER);
		printk("Consumer received: %ld\n", received_data);
	}
}

K_THREAD_DEFINE(producer_tid, 1024, producer_thread, NULL, NULL, NULL, 7, 0, 0);
K_THREAD_DEFINE(consumer_tid, 1024, consumer_thread, NULL, NULL, NULL, 7, 0, 0);

