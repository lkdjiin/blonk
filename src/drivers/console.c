#include "console.h"

void cls(void)
{
  char *video_ptr = (char*)VGA;
  for(unsigned int i = 0; i < ROWS * COLS; i++) {
    *video_ptr++ = ' ';
    *video_ptr++ = WHITE;
  }
}
