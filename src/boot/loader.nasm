%include "constants.nasm"
org LOADER_ADDRESS
bits 16

; On arrive ici par un saut de boot, mais on réinitialise quand même les
; segments et la pile : ce programme est indépendant.
xor ax, ax
mov ds, ax
mov es, ax
mov ss, ax
mov sp, BOOT_ADDRESS
cld

; Réinitialisation du disque dur
drive_reset:
  mov ah, 0
  mov dl, [BOOT_DRIVE]
  int 0x13
  jc drive_reset
; Charger le kernel
; Il est situé dans le troisième secteur du disque dur.
mov ax, KERNEL_ADDRESS / 16
mov es, ax
xor bx, bx
mov ah, 0x02
mov al, 1
mov ch, 0
mov cl, 3
mov dh, 0
mov dl, [BOOT_DRIVE]
int 0x13
jc drive_reset

; ----------------------------------------------------------------------
; Activation de la GDT
cli
lgdt [gdt_pointer]
; On ne réactive pas les interruptions maintenant, on attendra d'en avoir
; besoin.
mov eax, cr0
or eax, 1
mov cr0, eax

; ----------------------------------------------------------------------
; Le saut est encore assemblé en 16 bits : l'offset est codé sur 16 bits,
; il faut donc que initialize_segments tienne dans 0xffff.
jmp 8:initialize_segments

; ----------------------------------------------------------------------
; Définition de la Global Descriptor Table
;
gdt_start:
  ; Null descriptor
  dd 0, 0

  ; Code descriptor
  dw 0xffff     ;  0 - 15
  dw 0          ; 16 - 31
  db 0          ; 32 - 39
  db 0b10011010 ; 40 - 47
  db 0b11001111 ; 48 - 55
  db 0          ; 56 - 63

  ; Data descriptor
  dw 0xffff
  dw 0
  db 0
  db 0b10010010
  db 0b11001111
  db 0
gdt_end:

gdt_pointer:
  dw gdt_end - gdt_start - 1
  dd gdt_start

bits 32
; ----------------------------------------------------------------------
initialize_segments:
  mov ax, 0x10 ; tous les segments de données reçoivent le sélecteur 0x10
  mov ds, ax
  mov es, ax
  mov fs, ax
  mov gs, ax
  mov ss, ax
  mov esp, STACK_TOP ; la pile commence à 0x90000

; ----------------------------------------------------------------------
; On saute dans le kernel
jmp KERNEL_ADDRESS

times 512-($-$$) db 0
