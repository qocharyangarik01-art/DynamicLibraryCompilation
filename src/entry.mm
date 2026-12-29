#include "offsets.hpp"
#include <dlfcn.h>
#include <os/log.h>
#include <pthread.h>
#include <unistd.h>

extern bool ResolverInit();
extern "C" void OllieMenuInstall(void);
extern "C" void OllieMenuToggle(void);

namespace {
void* worker(void*) {
    for (int i = 0; i < 600; ++i) {
        if (dlopen(off::kImage, RTLD_NOLOAD | RTLD_NOW)) break;
        usleep(100 * 1000);
    }
    if (!ResolverInit()) return nullptr;

    OllieMenuInstall();
    os_log(OS_LOG_DEFAULT, "[olliE] menu installed");

    while (true) {
        usleep(16 * 1000);
    }
    return nullptr;
}
}

__attribute__((constructor))
static void on_load(void) {
    os_log(OS_LOG_DEFAULT, "[olliE] loaded, waiting for %s", off::kImage);
    pthread_t t;
    pthread_create(&t, nullptr, worker, nullptr);
    pthread_detach(t);
}
