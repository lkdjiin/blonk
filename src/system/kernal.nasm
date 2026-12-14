bits 32

global load_idt
global keyboard_handler
global spurious_handler
extern keyboard_handler_main

; ----------------------------------------------------------------------
;
keyboard_handler:
  ; FIXME Il faudra sauvegarder les registres avant l'appel, et les
  ; restaurer après. C'est acceptable pour cette étape.
  call keyboard_handler_main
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
