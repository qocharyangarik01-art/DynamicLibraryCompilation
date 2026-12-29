#include "offsets.hpp"
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <os/log.h>
#include <cstring>

namespace {
void*  (*p_domain_get)()                                         = nullptr;
void** (*p_domain_get_assemblies)(void*, size_t*)               = nullptr;
void*  (*p_assembly_get_image)(void*)                           = nullptr;
void*  (*p_class_from_name)(void*, const char*, const char*)    = nullptr;

uintptr_t g_base = 0;

uintptr_t find_image_base(const char* name) {
    for (uint32_t i = 0; i < _dyld_image_count(); ++i) {
        const char* img = _dyld_get_image_name(i);
        if (img && strstr(img, name))
            return reinterpret_cast<uintptr_t>(_dyld_get_image_header(i));
    }
    return 0;
}

template <typename T>
T resolve_sym(const char* name) {
    void* h = dlopen(off::kImage, RTLD_NOLOAD | RTLD_NOW);
    if (!h) return nullptr;
    return reinterpret_cast<T>(dlsym(h, name));
}

bool resolve_il2cpp() {
    p_domain_get = resolve_sym<decltype(p_domain_get)>("il2cpp_domain_get");
    p_domain_get_assemblies = resolve_sym<decltype(p_domain_get_assemblies)>("il2cpp_domain_get_assemblies");
    p_assembly_get_image = resolve_sym<decltype(p_assembly_get_image)>("il2cpp_assembly_get_image");
    p_class_from_name = resolve_sym<decltype(p_class_from_name)>("il2cpp_class_from_name");
    return p_domain_get && p_assembly_get_image && p_class_from_name;
}

void* find_class(const char* ns, const char* name) {
    if (!p_domain_get || !p_class_from_name) return nullptr;
    void* domain = p_domain_get();
    size_t n = 0;
    void** asm_list = p_domain_get_assemblies(domain, &n);
    for (size_t i = 0; i < n; ++i) {
        void* img = p_assembly_get_image(asm_list[i]);
        void* cls = p_class_from_name(img, ns, name);
        if (cls) return cls;
    }
    return nullptr;
}
}

uintptr_t ResolverBase() { return g_base; }

bool ResolverInit() {
    g_base = find_image_base(off::kImage);
    if (!g_base) {
        os_log(OS_LOG_DEFAULT, "[olliE] image %s not found", off::kImage);
        return false;
    }
    if (!resolve_il2cpp()) {
        os_log(OS_LOG_DEFAULT, "[olliE] il2cpp symbols missing");
        return false;
    }
    os_log(OS_LOG_DEFAULT, "[olliE] resolver up, base=0x%lx", g_base);
    return true;
}

void* ResolverClass(const char* ns, const char* name) {
    return find_class(ns, name);
}
