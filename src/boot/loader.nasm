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


; Charger l'entête du fichier ELF. On réutilise BOOT_ADDRESS qui ne sert
; plus. Le début du ELF est situé dans le troisième secteur du disque dur.
mov ax, BOOT_ADDRESS / 16
mov es, ax
xor bx, bx
mov cl, 3
call read_sector


; Trouver le point d'entrée du kernel dans ELF
mov eax, [BOOT_ADDRESS + ELF_ENTRY_OFFSET]
mov [kernel_entry_point], eax

; Parcourir la table des descriptions de segments et charger ceux qui
; nous intéressent :
; - le code, flags == 5 (lecture + exécution)
; - les constantes, flags == 4 (lecture seule), en excluant celle de
;   l'offset 0 qui ne contient que l'entête ELF
;
mov bx, ELF_PHT
mov cx, [BOOT_ADDRESS + ELF_PH_NUM_OFFSET] ; nombre de descriptions
scan_segments:
  mov eax, [es:bx+ELF_PHT_FLAGS_OFFSET]
  cmp eax, 5 ; du code ?
  je .load_segment
  cmp eax, 4 ; des constantes ?
  jne .next
  mov eax, [es:bx+ELF_PHT_START_OFFSET]
  test eax, eax ; à l'offset 0, c'est l'entête ELF, on laisse tomber
  jz .next
.load_segment:
  push cx ; le compteur de descriptions
  push es ; la mémoire de l'entête ELF
  push bx ; la position dans la table
  ; Calculer le premier secteur dans le fichier ELF
  ; Formule : (3) + offset en secteurs du segment (offset / 512)
  mov eax, [es:bx+ELF_PHT_START_OFFSET]
  shr eax, 9 ; Division par 512
  add eax, 3
  mov cl, al
  ; Charger le segment à l'adresse voulue
  mov eax, [es:bx+ELF_PHT_ADDRESS_OFFSET]
  shr eax, 4 ; Division par 16 pour trouver le segment mémoire
  mov es, ax
  xor bx, bx
  call read_sector
  pop bx
  pop es
  pop cx
.next:
  add bx, ELF_PHT_ENTRY_SIZE
  dec cx
  jnz scan_segments

; Il faudrait maintenant regarder la taille du programme et charger les
; autres secteurs si besoin. Mais actuellement on sait que le programme
; tient dans un seul secteur. Alors ça peut encore attendre…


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
; Les routines 16 bits
; ----------------------------------------------------------------------


; ----------------------------------------------------------------------
; Réinitialisation du disque dur
;
drive_reset:
  mov ah, 0
  mov dl, [BOOT_DRIVE]
  int 0x13
  jc drive_reset
  ret

; ----------------------------------------------------------------------
; Charger deux secteurs à partir de cl
;
; FIXME: on lit toujours 2 secteurs, quel que soit le segment. Il faudra
; lire le nombre de secteurs réellement occupés dès que le kernel grossira.
;
; cl    - secteur de départ (1 - 63)
; es:bx - adresse du buffer
;
read_sector:
  call drive_reset
  mov ah, 0x02
  mov al, 2    ; 2 secteurs FIXME hack provisoire
  mov ch, 0    ; cylindre
  mov dh, 0    ; tête
  mov dl, [BOOT_DRIVE]
  int 0x13
  jc read_sector
  ret


; ----------------------------------------------------------------------
; Variables
; ----------------------------------------------------------------------

kernel_entry_point: dd 0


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
;
jmp [kernel_entry_point]

times 512-($-$$) db 0
