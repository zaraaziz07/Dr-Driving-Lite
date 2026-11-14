
; Dr. Driving Lite - Road and Bonnet
[org 0x0100]

start:      mov ax, 0x0013       ; set graphics mode
            int 0x10

            mov ax, 0x1010       ; set orange color
            mov bx, 32
            mov ch, 30
            mov cl, 0
            mov dh, 63
            int 0x10

            ; draw gray road
            mov ax, 0x0C08      ; gray pixel
            xor bx, bx
            mov dx, 20          ; starting row

roadrow:    mov cx, 60          ; starting column

roadcol:    int 0x10
            inc cx
            cmp cx, 260
            jne roadcol

            inc dx
            cmp dx, 170
            jne roadrow

            ; draw white lane lines
            mov ax, 0x0C0F      ; white pixel
            mov dx, 30

lanes:      mov cx, 126         ; first lane line
            int 0x10

            mov cx, 193         ; second lane line
            int 0x10

            inc dx
            cmp dx, 170
            jne lanes

            ; draw orange bonnet
            mov ax, 0x0C20      ; orange pixel
            mov dx, 170

bonnetrow:  mov cx, 0

bonnetcol:  int 0x10
            inc cx
            cmp cx, 320
            jne bonnetcol

            inc dx
            cmp dx, 190
            jne bonnetrow

            mov ah, 0           ; wait for keypress
            int 0x16

            mov ax, 0x0003      ; restore text mode
            int 0x10

            mov ax, 0x4c00      ; terminate program
            int 0x21
