// The C below `system.SystemC`. Every system compiles this one file, so each part is
// behind the preprocessor. Android reports itself as Linux to Blood: only `__ANDROID__`
// tells them apart.
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#ifdef __ANDROID__
#include <sys/system_properties.h>
#endif

#ifdef __ANDROID__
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
// Safe to call from several threads.
uint32_t bn_system_language(uint8_t *out, size_t cap) {
#ifdef __ANDROID__
    // The language the user chose, else the one the device shipped with.
    char value[PROP_VALUE_MAX] = {0};
    if (__system_property_get("persist.sys.locale", value) <= 0)
        __system_property_get("ro.product.locale", value);
    return put(out, cap, value);
#else
    // No answer yet on other systems.
    (void)out;
    (void)cap;
    return 0;
#endif
}
