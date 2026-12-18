#include <linux/module.h>
#include <linux/slab.h>
#include <linux/kallsyms.h>

int kmalloc_debug_enable;
EXPORT_SYMBOL(kmalloc_debug_enable);

struct kmem_cache *kmalloc_debug_caches[14];
EXPORT_SYMBOL(kmalloc_debug_caches);

void register_oplus_wfd_wlan_ops(void *ops)
{
}
EXPORT_SYMBOL(register_oplus_wfd_wlan_ops);

#ifndef CONFIG_KALLSYMS
int sprint_symbol(char *buffer, unsigned long address)
{
	return sprintf(buffer, "0x%lx", address);
}
EXPORT_SYMBOL_GPL(sprint_symbol);
#endif
