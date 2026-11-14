
; Dr. Driving Lite - Phase 1
[org 0x0100]

start:      mov ax, 0x0013       ; set graphics mode
            int 0x10
            call init_rowtab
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
            mov bx, 110
            mov dx, 118
            mov si, 18
            mov bp, 18
            mov al, 4
            call fill_rect
			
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
            mov dx, 150
            mov si, 110
            mov di, 210

bonnetrow:  mov cx, si

bonnetcol:  int 0x10
            inc cx
            cmp cx, di
            jne bonnetcol

            sub si, 5
            add di, 5
            inc dx
            cmp dx, 170
            jne bonnetrow

            ; draw black dashboard
            mov ax, 0xA000
            mov es, ax
            mov di, 54400
            mov al, 0
            mov cx, 9600
            cld
            rep stosb
			
			
            ; draw outer steering wheel edge
            mov byte [wheelcolor], 7
            mov bx, 44
            call drawcircle

            ; draw thick black steering wheel
            mov byte [wheelcolor], 0
            mov bx, 43

wheelrim:   push bx
            call drawcircle
            pop bx

            dec bx
            cmp bx, 34
            jne wheelrim

            ; draw inner steering wheel edge
            mov byte [wheelcolor], 7
            mov bx, 34
            call drawcircle

            ; draw horizontal spoke
            mov ax, 0x0C08
            xor bx, bx
            mov dx, 179

spokerow:   mov cx, 267

spokecol:   int 0x10
            inc cx
            cmp cx, 320
            jne spokecol

            inc dx
            cmp dx, 183
            jne spokerow

            ; draw lower spoke
            mov ax, 0x0C08
            mov dx, 182

verticalrow:
            mov cx, 297

verticalcol:
            int 0x10
            inc cx
            cmp cx, 304
            jne verticalcol

            inc dx
            cmp dx, 200
            jne verticalrow

            ; draw round gray center
            mov byte [wheelcolor], 7
            mov bx, 10

hub:        push bx
            call drawcircle
            pop bx

            dec bx
            cmp bx, 0
            jne hub

            ; draw dark center
            mov byte [wheelcolor], 8
            mov bx, 5

hubcenter:  push bx
            call drawcircle
            pop bx

            dec bx
            cmp bx, 0
            jne hubcenter

            mov ax, 0x0C08
            mov cx, 300
            mov dx, 181
            int 0x10

            ; wait for keypress
            mov ah, 0
            int 0x16

            ; restore text mode
            mov ax, 0x0003
            int 0x10

            ; terminate program
            mov ax, 0x4c00
            int 0x21

wheelcolor: db 0

; draw circle using integer calculations
drawcircle: mov di, bx
            xor si, si
            mov bp, 1
            sub bp, bx

circleloop: mov cx, 300
            add cx, si
            mov dx, 181
            add dx, di
            call putpixel

            mov cx, 300
            sub cx, si
            mov dx, 181
            add dx, di
            call putpixel

            mov cx, 300
            add cx, si
            mov dx, 181
            sub dx, di
            call putpixel

            mov cx, 300
            sub cx, si
            mov dx, 181
            sub dx, di
            call putpixel

            mov cx, 300
            add cx, di
            mov dx, 181
            add dx, si
            call putpixel

            mov cx, 300
            sub cx, di
            mov dx, 181
            add dx, si
            call putpixel

            mov cx, 300
            add cx, di
            mov dx, 181
            sub dx, si
            call putpixel

            mov cx, 300
            sub cx, di
            mov dx, 181
            sub dx, si
            call putpixel

            inc si
            cmp bp, 0
            jl smallstep

            dec di
            mov ax, si
            sub ax, di
            shl ax, 1
            add bp, ax
            inc bp
            jmp nextpoint

smallstep:  mov ax, si
            shl ax, 1
            add bp, ax
            inc bp

nextpoint:  cmp si, di
            jle circleloop
            ret

; draw pixel only inside screen boundaries
putpixel:   cmp cx, 320
            jae skipixel

            cmp dx, 200
            jae skipixel

            push ax
            push bx
            push cx
            push dx

            mov ah, 0x0C
            mov al, [wheelcolor]
            xor bx, bx
            int 0x10

            pop dx
            pop cx
            pop bx
            pop ax

skipixel:   ret
%include "core/video.asm"