%include "constants.nasm"

org KERNEL_ADDRESS
bits 32

; Afficher le numéro de version au centre de l'écran
mov ebx, VIDEO_RAM + 0x72a
mov byte [ebx], '0'
inc ebx
inc ebx
mov byte [ebx], '0'
inc ebx
inc ebx
mov byte [ebx], '8'

cli
hlt

times 512-($-$$) db 0
