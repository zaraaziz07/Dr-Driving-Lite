
; Dr. Driving Lite - Phase 1
[org 0x0100]

start:      mov ax, 0x0013       ; set graphics mode
            int 0x10

            ; set orange color
            mov ax, 0x1010
            mov bx, 32
            mov dh, 63
            mov ch, 30
            mov cl, 0
            int 0x10

            ; set sky blue color
            mov ax, 0x1010
            mov bx, 33
            mov dh, 35
            mov ch, 50
            mov cl, 63
            int 0x10

            ; set grass green color
            mov ax, 0x1010
            mov bx, 34
            mov dh, 28
            mov ch, 43
            mov cl, 23
            int 0x10

            ; draw sky
            mov ax, 0xA000
            mov es, ax
            xor di, di
            mov al, 33
            mov cx, 32000
            cld
            rep stosb

            ; draw grass
            mov al, 34
            mov cx, 32000
            rep stosb

            ; draw perspective road
            mov ax, 0x0C08
            xor bx, bx
            mov dx, 100
            mov si, 140
            mov di, 180

roadrow:    mov cx, si

roadcol:    int 0x10
            inc cx
            cmp cx, di
            jne roadcol

            sub si, 2
            add di, 2
            inc dx
            cmp dx, 170
            jne roadrow

            ; draw white road edges
            mov ax, 0x0C0F
            mov dx, 100
            mov si, 140
            mov di, 179

edgerow:    mov cx, si
            int 0x10

            mov cx, di
            int 0x10

            sub si, 2
            add di, 2
            inc dx
            cmp dx, 170
            jne edgerow

            ; draw dashed lane markings
            mov ax, 0x0C0F
            mov dx, 106
            mov si, 148
            mov di, 172

lanes:      cmp dx, 112
            jb nextlane

            cmp dx, 120
            jb drawlane

            cmp dx, 133
            jb nextlane

            cmp dx, 146
            jb drawlane

            cmp dx, 157
            jb nextlane

drawlane:   mov cx, si
            int 0x10

            mov cx, di
            int 0x10

nextlane:   dec si
            inc di
            inc dx
            cmp dx, 170
            jne lanes

            ; draw first traffic car - red
            mov ax, 0x0C04
            mov dx, 118

car1row:    mov cx, 110

car1col:    int 0x10
            inc cx
            cmp cx, 128
            jne car1col

            inc dx
            cmp dx, 136
            jne car1row

            ; draw second traffic car - blue
            mov ax, 0x0C01
            mov dx, 133

car2row:    mov cx, 148

car2col:    int 0x10
            inc cx
            cmp cx, 171
            jne car2col

            inc dx
            cmp dx, 150
            jne car2row

            ; draw third traffic car - green
            mov ax, 0x0C02
            mov dx, 117

car3row:    mov cx, 195

car3col:    int 0x10
            inc cx
            cmp cx, 207
            jne car3col

            inc dx
            cmp dx, 130
            jne car3row

   
            ; draw orange bonnet
            mov ax, 0x0C20
            xor bx, bx
            mov dx, 155
            mov si, 100
            mov di, 220

bonnetrow:  mov cx, si

bonnetcol:  int 0x10
            inc cx
            cmp cx, di
            jne bonnetcol

            sub si, 5
            add di, 5
            inc dx
            cmp dx, 175
            jne bonnetrow

            ; draw black dashboard
            mov ax, 0xA000
            mov es, ax
            mov di, 56000
            mov al, 0
            mov cx, 8000
            cld
            rep stosb


            ; terminate program
            mov ax, 0x4c00
            int 0x21
