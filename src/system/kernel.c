#define VGA  0xb8000
#define CYAN 3

void kernel(void)
{
  char *video_ptr = (char*)VGA;

  video_ptr[1834] = '0';
  video_ptr[1835] = CYAN;
  video_ptr[1836] = '0';
  video_ptr[1837] = CYAN;
  video_ptr[1838] = '1';
  video_ptr[1839] = CYAN;
  video_ptr[1840] = '0';
  video_ptr[1841] = CYAN;

  for(;;);
}
