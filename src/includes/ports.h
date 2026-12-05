#ifndef BLONK_PORTS_H
#define BLONK_PORTS_H

#include <stdint.h>

#define VGA_CONTROL_REGISTER 0x3d4
#define VGA_DATA_REGISTER    0x3d5
#define VGA_CURSOR_LO        0xf
#define VGA_CURSOR_HI        0xe

void port_write_8(uint16_t, uint8_t);

#endif // !BLONK_PORTS_H
