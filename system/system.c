// The C below `system.SystemC`. Every system compiles this one file, so each part is
// behind the preprocessor. Android reports itself as Linux to Blood: only `__ANDROID__`
// tells them apart. iOS reports itself as macOS: only `TARGET_OS_IPHONE` tells them apart.
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#ifdef __APPLE__
#include <TargetConditionals.h>
#endif
#ifdef __ANDROID__
#include <sys/system_properties.h>
#elif defined(__APPLE__) && TARGET_OS_IPHONE
#include <CoreFoundation/CoreFoundation.h>
#endif

#if defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
// Copies `text` without its NUL and returns its length, or 0 if it does not fit.
static uint32_t put(uint8_t *out, size_t cap, const char *text) {
    size_t n = strlen(text);
    if (n == 0 || n > cap) return 0;
    memcpy(out, text, n);
    return (uint32_t)n;
}
#endif

// Writes the system language as a BCP 47 tag into `out`, which holds `cap` bytes, and
// returns the length written. Returns 0 if the language is unknown or does not fit.
// On iOS the app that links this has to link CoreFoundation.
// Safe to call from several threads.
uint32_t bn_system_language(uint8_t *out, size_t cap) {
#ifdef __ANDROID__
    // The language the user chose, else the one the device shipped with.
    char value[PROP_VALUE_MAX] = {0};
    if (__system_property_get("persist.sys.locale", value) <= 0)
        __system_property_get("ro.product.locale", value);
    return put(out, cap, value);
#elif defined(__APPLE__) && TARGET_OS_IPHONE
    // The first of the languages the user prefers. CoreFoundation is a plain C API, so
    // this file needs no Objective-C.
    CFArrayRef languages = CFLocaleCopyPreferredLanguages();
    if (languages == NULL) return 0;
    char value[128] = {0};
    if (CFArrayGetCount(languages) > 0) {
        CFStringRef first = (CFStringRef)CFArrayGetValueAtIndex(languages, 0);
        if (!CFStringGetCString(first, value, sizeof value, kCFStringEncodingUTF8)) value[0] = '\0';
    }
    CFRelease(languages);
    return put(out, cap, value);
#else
    // No answer yet on other systems.
    (void)out;
    (void)cap;
    return 0;
#endif
}
