#include "console.h"
#include "ports.h"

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
  cursor_home();
}


// ---------------------------------------------------------------------
// Met à jour le curseur dans le contrôleur VGA
//
// Ne retourne rien.
//
static void cursor_update(void)
{
  port_write_8(VGA_CONTROL_REGISTER, VGA_CURSOR_HI);
  port_write_8(VGA_DATA_REGISTER, cursor_index >> 8);
  port_write_8(VGA_CONTROL_REGISTER, VGA_CURSOR_LO);
  port_write_8(VGA_DATA_REGISTER, cursor_index);
}

// ---------------------------------------------------------------------
// Déplace le curseur dans le coin supérieur gauche
//
// Ne retourne rien.
//
void cursor_home(void)
{
  cursor_index = 0;
  cursor_update();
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
    if (str[position] == '\n') {
      uint8_t row = cursor_index / COLS;
      uint8_t col = cursor_index % COLS;
      uint8_t video_delta = (COLS - col) * 2;

      position++;
      video_ptr += video_delta;
      cursor_index = (row + 1) * COLS;
    } else {
      *video_ptr = str[position++];
      video_ptr += 2;
      cursor_index++;
    }
  }

  cursor_update();

  return position;
}


// ---------------------------------------------------------------------
// Affiche une chaîne de caractères et ajoute un saut de ligne
//
// str - La chaîne à afficher
//
// Affiche la chaîne à la position courante du curseur, passe au début de
// la ligne suivante, puis met à jour la position du curseur.
//
// Retourne le nombre de caractères affichés (sans le saut de ligne).
//
size_t puts(const char* str)
{
  size_t val = print(str);
  print("\n");
  return val;
}
