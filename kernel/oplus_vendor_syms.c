#include <linux/module.h>
#include <linux/slab.h>

int kmalloc_debug_enable;
EXPORT_SYMBOL(kmalloc_debug_enable);

struct kmem_cache *kmalloc_debug_caches[14];
EXPORT_SYMBOL(kmalloc_debug_caches);

void register_oplus_wfd_wlan_ops(void *ops)
{
}
EXPORT_SYMBOL(register_oplus_wfd_wlan_ops);
