bits 32

global load_idt
global keyboard_handler
global spurious_handler
extern keyboard_handler_main

; ----------------------------------------------------------------------
;
keyboard_handler:
  pusha
  mov ax, ds
  push eax
  mov ax, 0x10
  mov ds, ax
  mov es, ax
  mov fs, ax
  mov gs, ax
  call keyboard_handler_main
  pop eax
  mov ds, ax
  mov es, ax
  mov fs, ax
  mov gs, ax
  popa
  iretd


; ----------------------------------------------------------------------
; Il est important de ne rien faire, même pas un _acknowledgement_.
; Voir https://wiki.osdev.org/8259_PIC#Spurious_IRQs
;
spurious_handler:
  iretd


; ----------------------------------------------------------------------
;
load_idt:
  mov edx, [esp + 4]
  lidt [edx]
  sti
  ret
