[org 0x0100]

start:      mov ax, 0x0013       ; set graphics mode
            int 0x10            ; BIOS video service

            mov ah, 0           ; wait for keypress
            int 0x16            ; BIOS keyboard service

            mov ax, 0x0003      ; restore text mode
            int 0x10

            mov ax, 0x4c00      ; terminate program
            int 0x21
