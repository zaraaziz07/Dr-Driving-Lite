
; Dr. Driving Lite - Orange Bonnet
[org 0x0100]

start:      mov ax, 0x0013       ; set graphics mode
            int 0x10

            mov ax, 0x1010       ; set orange color
            mov bx, 32          ; color number
            mov ch, 30          ; green
            mov cl, 0           ; blue
            mov dh, 63          ; red
            int 0x10

            mov ax, 0x0C20      ; draw orange pixel
            xor bx, bx          ; page 0
            mov dx, 170         ; starting row

l1:         mov cx, 0           ; starting column

l2:         int 0x10            ; draw pixel
            inc cx             ; next column
            cmp cx, 320
            jne l2

            inc dx             ; next row
            cmp dx, 190
            jne l1

            mov ah, 0           ; wait for keypress
            int 0x16

            mov ax, 0x0003      ; restore text mode
            int 0x10

            mov ax, 0x4c00      ; terminate program
            int 0x21
