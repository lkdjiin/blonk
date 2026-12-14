#ifndef BLONK_PORTS_H
#define BLONK_PORTS_H

#include <stdint.h>

#define VGA_CONTROL_REGISTER 0x3d4
#define VGA_DATA_REGISTER    0x3d5
#define VGA_CURSOR_LO        0xf
#define VGA_CURSOR_HI        0xe
#define PIC1_COMMAND         0x20
#define PIC1_DATA            0x21
#define PIC2_COMMAND         0xa0
#define PIC2_DATA            0xa1

uint8_t port_read_8(uint16_t);
void port_write_8(uint16_t, uint8_t);

#endif // !BLONK_PORTS_H
