#include "kernel.h"

void kernel(void)
{
  idt_init();

  cls();
  puts("BLONK! 0.0.17");
  puts("Type help if you are lost.");
  print("> ");
  for(;;);
}
