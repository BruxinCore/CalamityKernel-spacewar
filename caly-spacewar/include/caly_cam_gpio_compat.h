#ifndef CALY_CAM_GPIO_COMPAT_H
#define CALY_CAM_GPIO_COMPAT_H
struct gpio {
	unsigned gpio;
	unsigned long flags;
	const char *label;
};
extern int gpio_request_one(unsigned gpio, unsigned long flags, const char *label);
extern void gpio_free(unsigned gpio);
static inline int gpio_request_array(const struct gpio *array, unsigned long num)
{
	unsigned long i;
	int err;
	for (i = 0; i < num; i++, array++) {
		err = gpio_request_one(array->gpio, array->flags, array->label);
		if (err)
			goto err_free;
	}
	return 0;
err_free:
	while (i--)
		gpio_free((--array)->gpio);
	return err;
}
static inline void gpio_free_array(const struct gpio *array, unsigned long num)
{
	while (num--)
		gpio_free((array++)->gpio);
}
#endif
