#include "idt.h"

__attribute__((aligned(0x10))) idt_entry_t idt[IDT_SIZE];


[[maybe_unused]] static void idt_set_entry(int n, uint32_t handler)
{
  idt[n].low_offset = handler & 0xffff;
  idt[n].selector = 0x08;
  idt[n].always0 = 0;
  idt[n].flags = 0x8e;
  idt[n].high_offset = (handler & 0xffff0000) >> 16;
}


void idt_init(void)
{
  idt_set_entry(0x21, (uint32_t)keyboard_handler);
  idt_set_entry(0x27, (uint32_t)spurious_handler);
  idt_set_entry(0x2f, (uint32_t)spurious_handler);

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

  // Remplir la table IDT
  idtr_t idtr;
  idtr.limit = sizeof(idt_entry_t) * IDT_SIZE - 1;
  idtr.base = (uint32_t)idt;
  load_idt(&idtr);
}
