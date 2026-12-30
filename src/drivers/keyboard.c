#include "keyboard.h"
#include "azerty.h"

void keyboard_init(void)
{
  // Activer l'IRQ1
  port_write_8(PIC1_DATA, 0b11111101);
}

void keyboard_handler_main(void)
{
  char ch[] = " ";
  uint8_t status = port_read_8(KEYBOARD_STATUS_PORT);

  if (!(status & 1)) { // Le buffer clavier est vide
    port_write_8(PIC1_COMMAND, 0x20); // Fin de l'interruption
    return;
  }

  uint8_t scan_code = port_read_8(KEYBOARD_DATA_PORT);
  port_write_8(PIC1_COMMAND, 0x20); // Fin de l'interruption

  if (scan_code > 127) {
    return;
  }
  ch[0] = keymap[scan_code];
  print(ch);
}
