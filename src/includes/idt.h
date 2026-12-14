#ifndef BLONK_IDT_H
#define BLONK_IDT_H

#include "ports.h"

#define IDT_SIZE 256

typedef struct {
  uint16_t low_offset;
  uint16_t selector;
  uint8_t always0;
  uint8_t flags;
  uint16_t high_offset;
} __attribute__((packed)) idt_entry_t;

typedef struct {
  uint16_t limit;
  uint32_t base;
} __attribute__((packed)) idtr_t;

void idt_init(void);
extern void keyboard_handler(void);
extern void spurious_handler(void);
extern void load_idt(idtr_t*);

#endif // !BLONK_IDT_H
