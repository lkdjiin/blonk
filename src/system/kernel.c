#include "console.h"

void kernel(void)
{
  cls();
  puts("BLONK! 0.0.14");
  puts("Type help if you are lost.");
  print("> ");
  for(;;);
}
