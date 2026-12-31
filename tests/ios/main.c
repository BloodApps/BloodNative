// The smallest host for the probe: a command line program, which `simctl spawn` runs in
// the simulator without an app bundle. run.sh reads what it prints.
#include <stdint.h>
#include <stdio.h>
#include "probe.h"

// Asks Blood once. Prints `language=<tag>`, or `trap=<message>` and returns 2 if the
// Blood code trapped.
int main(void) {
    uint8_t buf[64];
    uint32_t n = probe_language(buf, sizeof buf);
    // A trapped call returns 0, so the trap code comes first.
    if (blood_last_trap_code()) {
        printf("trap=%s\n", blood_last_trap_msg());
        return 2;
    }
    printf("language=%.*s\n", (int)n, (const char *)buf);
    return 0;
}
