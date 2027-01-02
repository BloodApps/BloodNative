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
#elif defined(__linux__)
#include <stdlib.h>
#endif

#if defined(__ANDROID__) || defined(__linux__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
// Copies `text` without its NUL and returns its length, or 0 if it does not fit.
static uint32_t put(uint8_t *out, size_t cap, const char *text) {
    size_t n = strlen(text);
    if (n == 0 || n > cap) return 0;
    memcpy(out, text, n);
    return (uint32_t)n;
}
#endif

#if defined(__linux__) && !defined(__ANDROID__)
static int lower(char c) { return c >= 'a' && c <= 'z'; }
static int upper(char c) { return c >= 'A' && c <= 'Z'; }
static int digit(char c) { return c >= '0' && c <= '9'; }

// Turns a locale name such as `de_DE.UTF-8@euro` into the tag `de-DE`. Writes nothing for
// `C`, `POSIX` and every name that is not a language with an optional region.
static uint32_t put_locale(uint8_t *out, size_t cap, const char *locale) {
    char tag[8]; // The longest is three letters, `-`, three digits and the NUL.
    size_t n = 0;
    while (n < 3 && lower(locale[n])) {
        tag[n] = locale[n];
        n++;
    }
    if (n < 2) return 0; // `C` ends here.
    const char *rest = locale + n;
    if (*rest == '_') {
        rest++;
        size_t len = 0;
        if (upper(rest[0]) && upper(rest[1])) len = 2;
        else if (digit(rest[0]) && digit(rest[1]) && digit(rest[2])) len = 3;
        if (len == 0) return 0;
        tag[n++] = '-';
        memcpy(tag + n, rest, len);
        n += len;
        rest += len;
    }
    // Only a codeset or a modifier may follow. This also rejects `POSIX` and paths.
    if (*rest != '\0' && *rest != '.' && *rest != '@') return 0;
    tag[n] = '\0';
    return put(out, cap, tag);
}
#endif

// Writes the system language as a BCP 47 tag into `out`, which holds `cap` bytes, and
// returns the length written. Returns 0 if the language is unknown or does not fit.
// On iOS the app that links this has to link CoreFoundation.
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
#elif defined(__linux__)
    // The language of messages: the first of these variables that is set and not empty.
    const char *names[] = {"LC_ALL", "LC_MESSAGES", "LANG"};
    for (size_t i = 0; i < sizeof names / sizeof *names; i++) {
        const char *value = getenv(names[i]);
        if (value != NULL && value[0] != '\0') return put_locale(out, cap, value);
    }
    return 0;
#else
    // No answer yet on Windows and macOS.
    (void)out;
    (void)cap;
    return 0;
#endif
}
