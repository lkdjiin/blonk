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

; Trouver le segment exécutable
mov bx, ELF_PHT
find_exec:
  mov eax, [es:bx+ELF_PHT_FLAGS_OFFSET]
  and eax, 1
  jnz .extract_data
  add bx, ELF_PHT_ENTRY_SIZE
  jmp find_exec
.extract_data:
  mov eax, [es:bx+ELF_PHT_START_OFFSET]
  mov [kernel_image_start], eax
  mov eax, [es:bx+ELF_PHT_ADDRESS_OFFSET]
  mov [kernel_address], eax
  mov eax, [es:bx+ELF_PHT_SIZE_OFFSET]
  mov [kernel_size], eax

; Maintenant il faut calculer le premier secteur du programme.
; kernel_image_start est toujours un multiple de 512 puisque le linker
; aligne tous les segments sur 4 Ko par défaut.
;
; Sx : le secteur à trouver, le 1er du programme
; Se : 1er secteur du fichier ELF (codé en dur, c'est 3)
; So = kernel_image_start / 512, l'offset en secteur dans le fichier ELF
; Sx = So + Se
mov eax, [kernel_image_start]
shr eax, 9 ; Division par 512
add eax, 3 ; Sx est trouvé
mov [kernel_start_sector], al ; On le sauvegarde

; On peut charger le programme
mov eax, [kernel_address]
shr eax, 4 ; Division par 16 pour trouver le segment
mov es, ax
xor bx, bx
mov cl, [kernel_start_sector]
call read_sector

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
; Charger un secteur
;
; cl    - secteur (1 - 63)
; es:bx - adresse du buffer
;
read_sector:
  call drive_reset
  mov ah, 0x02
  mov al, 1    ; 1 seul secteur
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
kernel_image_start: dd 0
kernel_address: dd 0
kernel_size: dd 0
kernel_start_sector: db 0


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
