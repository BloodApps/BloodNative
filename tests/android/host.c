// The smallest host for the probe: a NativeActivity without Java, which asks Blood once,
// logs the answer under the tag `bnprobe` and closes. run.sh reads that log.
#include <android/log.h>
#include <android/native_activity.h>
#include <stddef.h>
#include <stdint.h>
#include "probe.h"

// What NativeActivity calls when it starts. It logs `language=<tag>`, or `trap=<message>`
// if the Blood code trapped.
__attribute__((visibility("default")))
void ANativeActivity_onCreate(ANativeActivity *activity, void *saved, size_t saved_size) {
    (void)saved;
    (void)saved_size;
    uint8_t buf[64];
    uint32_t n = probe_language(buf, sizeof buf);
    // A trapped call returns 0, so the trap code comes first.
    if (blood_last_trap_code())
        __android_log_print(ANDROID_LOG_ERROR, "bnprobe", "trap=%s", blood_last_trap_msg());
    else
        __android_log_print(ANDROID_LOG_INFO, "bnprobe", "language=%.*s", (int)n, (const char *)buf);
    ANativeActivity_finish(activity);
}
