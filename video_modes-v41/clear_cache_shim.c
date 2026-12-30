/* Local __clear_cache for freestanding builds (replaces libgcc). */
void __clear_cache(void *start, void *end);
void __clear_cache(void *start, void *end) {
    unsigned long p = (unsigned long)start & ~63ul;
    __asm__ volatile("dsb sy" ::: "memory");
    while (p < (unsigned long)end) {
        __asm__ volatile("dc civac, %0" :: "r"(p) : "memory");
        __asm__ volatile("ic ivau, %0" :: "r"(p) : "memory");
        p += 64ul;
    }
    __asm__ volatile("dsb sy" ::: "memory");
    __asm__ volatile("isb" ::: "memory");
}
