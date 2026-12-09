#include "idt.h"

void idt_init(void)
{
  // Initialisation de la reprogrammation des deux PIC
  port_write_8(PIC1_COMMAND, 0x11);
  port_write_8(PIC2_COMMAND, 0x11);
  // Nouveaux vecteurs
  port_write_8(PIC1_DATA, 0x20);
  port_write_8(PIC2_DATA, 0x28);
  // Relier le second PIC au premier en cascade
  port_write_8(PIC1_DATA, 0x04);
  port_write_8(PIC2_DATA, 0x02);
  // Mode x86
  port_write_8(PIC1_DATA, 1);
  port_write_8(PIC2_DATA, 1);
  // Masquer les interruptions
  port_write_8(PIC1_DATA, 0xff);
  port_write_8(PIC2_DATA, 0xff);
}
