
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

            ; draw first traffic car - red
            mov ax, 0x0C04
            xor bx, bx
            mov dx, 45

car1row:    mov cx, 85

car1col:    int 0x10
            inc cx
            cmp cx, 105
            jne car1col

            inc dx
            cmp dx, 70
            jne car1row

            ; draw second traffic car - blue
            mov ax, 0x0C01
            mov dx, 80

car2row:    mov cx, 149

car2col:    int 0x10
            inc cx
            cmp cx, 171
            jne car2col

            inc dx
            cmp dx, 110
            jne car2row

            ; draw third traffic car - green
            mov ax, 0x0C02
            mov dx, 45

car3row:    mov cx, 216

car3col:    int 0x10
            inc cx
            cmp cx, 238
            jne car3col

            inc dx
            cmp dx, 75
            jne car3row


            ; draw orange bonnet
            mov ax, 0x0C20       ; orange pixel
            xor bx, bx           ; page 0
            mov dx, 155          ; starting row
            mov si, 75           ; left boundary
            mov di, 245          ; right boundary

bonnetrow:  mov cx, si           ; start from left boundary

bonnetcol:  int 0x10             ; draw orange pixel
            inc cx              ; next column
            cmp cx, di           ; reached right boundary?
            jne bonnetcol

            dec si               ; expand bonnet to left
            inc di               ; expand bonnet to right
            inc dx               ; next row
            cmp dx, 195
            jne bonnetrow

            mov ax, 0x4c00      ; terminate program
            int 0x21
