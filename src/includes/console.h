#ifndef BLONK_CONSOLE_H
#define BLONK_CONSOLE_H

#define VGA   0xb8000
#define COLS  80
#define ROWS  25
#define CYAN  0x3
#define WHITE 0xf

#include <stddef.h>
#include <stdint.h>

void cls(void);
size_t print(const char*);

#endif /* !BLONK_CONSOLE_H */
