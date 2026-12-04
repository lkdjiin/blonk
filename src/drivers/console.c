#include "console.h"

// Position du curseur dans l'écran, de 0 (coin supérieur gauche) à
// 1999 (coin inférieur droit).
//
static uint16_t cursor_index = 0;


// ---------------------------------------------------------------------
// Efface l'écran
//
void cls(void)
{
  char *video_ptr = (char*)VGA;
  for(unsigned int i = 0; i < ROWS * COLS; i++) {
    *video_ptr++ = ' ';
    *video_ptr++ = WHITE;
  }
}


// ---------------------------------------------------------------------
// Affiche une chaîne de caractères
//
// str - La chaîne à afficher
//
// Affiche la chaîne à la position courante du curseur, puis met à jour
// la position du curseur.
//
// Retourne le nombre de caractères affichés.
//
size_t print(const char* str)
{
  char *video_ptr = (char*)VGA;

  // x2 car une cellule d'écran est définie par 16 bits (caractère + couleur)
  uint16_t cursor_offset = cursor_index * 2;

  video_ptr += cursor_offset;

  uint16_t position = 0;
  while (str[position] != 0) {
    *video_ptr = str[position++];
    video_ptr += 2;
    cursor_index++;
  }

  return position;
}
