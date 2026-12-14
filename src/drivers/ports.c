#include "ports.h"

uint8_t port_read_8(uint16_t port)
{
  uint8_t result;
  asm volatile ("in %%dx, %%al" : "=a" (result) : "d" (port));
  return result;
}

void port_write_8(uint16_t port, uint8_t data)
{
  asm volatile ("out %%al, %%dx" : : "a" (data), "d" (port));
}
