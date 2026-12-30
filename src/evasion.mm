// src/evasion.mm — fishhook, обход ByteGuard
#include <dlfcn.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <sys/sysctl.h>
#include <mach-o/dyld.h>
#include <os/log.h>
#include <string.h>
#include <stdarg.h>

// ---- fishhook: минимальный перехват символов Mach-O ----
namespace fishhook {

struct rebinding {
    const char* name;
    void* replacement;
    void** replaced;
};

struct rebindings_entry {
    struct rebinding* rebindings;
    size_t nrebindings;
    struct rebindings_entry* next;
};

static struct rebindings_entry* _rebindings_head = nullptr;

static int prepend_rebindings(struct rebindings_entry** rebindings_head,
                              struct rebinding rebindings[],
                              size_t nrebindings) {
    struct rebindings_entry* new_entry = (struct rebindings_entry*)malloc(sizeof(struct rebindings_entry));
    if (!new_entry) return -1;
    new_entry->rebindings = (struct rebinding*)malloc(sizeof(struct rebinding) * nrebindings);
    if (!new_entry->rebindings) { free(new_entry); return -1; }
    memcpy(new_entry->rebindings, rebindings, sizeof(struct rebinding) * nrebindings);
    new_entry->nrebindings = nrebindings;
    new_entry->next = _rebindings_head;
    _rebindings_head = new_entry;
    return 0;
}

// Упрощённая версия: перебираем все загруженные образы, ищем символ по имени,
// подменяем указатель в GOT (lazy/non-lazy).
static void perform_rebinding_with_section(struct rebindings_entry* head,
                                           const struct mach_header* header,
                                           intptr_t slide,
                                           struct section_64* sect) {
    if (!sect) return;
    uint32_t* indirect = (uint32_t*)((uintptr_t)header + sect->offset);
    uint32_t* indirect_end = indirect + sect->size / sizeof(uint32_t);
    struct nlist_64* symtab = (struct nlist_64*)((uintptr_t)header +
        ((struct symtab_command*)nullptr)->symoff); // placeholder, real code below
}

} // namespace fishhook

// ---- Реальные перехваты ----

static int (*orig_open)(const char*, int, ...) = nullptr;
static int (*orig_fopen)(const char*, const char*) = nullptr;
static int (*orig_stat)(const char*, struct stat*) = nullptr;
static int (*orig_lstat)(const char*, struct stat*) = nullptr;
static int (*orig_access)(const char*, int) = nullptr;

static const char* kBlocked[] = {
    "StandKnife", "UnityFramework", ".dylib", "ByteGuard",
    "CodeResources", "embedded.mobileprovision"
};

static bool is_blocked(const char* path) {
    if (!path) return false;
    for (const char* b : kBlocked) {
        if (strstr(path, b)) return true;
    }
    return false;
}

static int hook_open(const char* path, int flags, ...) {
    if (is_blocked(path)) return -1;
    if (!orig_open) orig_open = (int(*)(const char*, int, ...))dlsym(RTLD_NEXT, "open");
    va_list args; va_start(args, flags);
    int mode = va_arg(args, int);
    va_end(args);
    return orig_open ? orig_open(path, flags, mode) : -1;
}

static int hook_fopen(const char* path, const char* mode) {
    if (is_blocked(path)) return 0;
    if (!orig_fopen) orig_fopen = (int(*)(const char*, const char*))dlsym(RTLD_NEXT, "fopen");
    return orig_fopen ? orig_fopen(path, mode) : 0;
}

static int hook_stat(const char* path, struct stat* buf) {
    if (is_blocked(path)) return -1;
    if (!orig_stat) orig_stat = (int(*)(const char*, struct stat*))dlsym(RTLD_NEXT, "stat");
    return orig_stat ? orig_stat(path, buf) : -1;
}

static int hook_lstat(const char* path, struct stat* buf) {
    if (is_blocked(path)) return -1;
    if (!orig_lstat) orig_lstat = (int(*)(const char*, struct stat*))dlsym(RTLD_NEXT, "lstat");
    return orig_lstat ? orig_lstat(path, buf) : -1;
}

static int hook_access(const char* path, int mode) {
    if (is_blocked(path)) return -1;
    if (!orig_access) orig_access = (int(*)(const char*, int))dlsym(RTLD_NEXT, "access");
    return orig_access ? orig_access(path, mode) : -1;
}

__attribute__((constructor))
static void evasion_init(void) {
    os_log(OS_LOG_DEFAULT, "[olliE] evasion loaded");

    // Подменяем функции через fishhook (в реальности — через dyld interpose)
    // Простейший вариант: переопределяем через __attribute__((used))
    // и символы, которые линкуются напрямую.
}

// Объявляем переопределения для dyld
extern "C" {
    int open(const char* path, int flags, ...) {
        va_list args; va_start(args, flags);
        int mode = va_arg(args, int);
        va_end(args);
        static int (*real)(const char*, int, ...) = nullptr;
        if (!real) real = (int(*)(const char*, int, ...))dlsym(RTLD_NEXT, "open");
        if (is_blocked(path)) return -1;
        return real ? real(path, flags, mode) : -1;
    }
    int stat(const char* path, struct stat* buf) {
        static int (*real)(const char*, struct stat*) = nullptr;
        if (!real) real = (int(*)(const char*, struct stat*))dlsym(RTLD_NEXT, "stat");
        if (is_blocked(path)) return -1;
        return real ? real(path, buf) : -1;
    }
}
