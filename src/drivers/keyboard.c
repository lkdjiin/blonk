#include "keyboard.h"

void keyboard_init(void)
{
  // Activer l'IRQ1
  port_write_8(PIC1_DATA, 0b11111101);
}

void keyboard_handler_main(void)
{
  [[maybe_unused]] uint8_t scan_code = port_read_8(KEYBOARD_DATA_PORT);

  print("*");

  // Fin de l'interruption
  port_write_8(PIC1_COMMAND, 0x20);
}
