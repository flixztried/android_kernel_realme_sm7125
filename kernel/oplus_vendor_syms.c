#include <linux/module.h>
#include <linux/slab.h>
#include <linux/jump_label.h>
#include <linux/percpu.h>

int kmalloc_debug_enable;
EXPORT_SYMBOL(kmalloc_debug_enable);

struct kmem_cache *kmalloc_debug_caches[14];
EXPORT_SYMBOL(kmalloc_debug_caches);

void register_oplus_wfd_wlan_ops(void *ops)
{
}
EXPORT_SYMBOL(register_oplus_wfd_wlan_ops);

DEFINE_STATIC_KEY_FALSE(arch_timer_read_ool_enabled);
EXPORT_SYMBOL_GPL(arch_timer_read_ool_enabled);

DEFINE_PER_CPU(const void *, timer_unstable_counter_workaround);
EXPORT_SYMBOL_GPL(timer_unstable_counter_workaround);
