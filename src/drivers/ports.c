#include "ports.h"

void port_write_8(uint16_t port, uint8_t data)
{
  asm volatile ("out %%al, %%dx" : : "a" (data), "d" (port));
}
