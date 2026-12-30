#ifndef BLONK_KEYBOARD_H
#define BLONK_KEYBOARD_H

#include "ports.h"
#include "console.h"

#define KEYBOARD_DATA_PORT   0x60
#define KEYBOARD_STATUS_PORT 0x64

void keyboard_init(void);

#endif //!BLONK_KEYBOARD_H
