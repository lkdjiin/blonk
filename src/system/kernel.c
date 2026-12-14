#include "kernel.h"

void kernel(void)
{
  idt_init();
  keyboard_init();

  cls();
  puts("BLONK! 0.0.18");
  puts("Type help if you are lost.");
  print("> ");
  for(;;);
}
