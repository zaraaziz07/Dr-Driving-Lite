
; Dr. Driving Lite - Phase 1
[org 0x0100]
jmp start
; draw perspective road
draw_road:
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

            ret

; draw one pixel
; CX = x, DX = y, AL = color
draw_pixel:
            push ax
            push bx
            push cx
            push dx

            mov ah, 0x0C
            xor bx, bx
            int 0x10

            pop dx
            pop cx
            pop bx
            pop ax
            ret


; draw a filled rectangle
; BX = x, DX = y
; SI = width, BP = height, AL = color
draw_rect:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            cmp si, 0
            je rect_end

            cmp bp, 0
            je rect_end

rect_row:   mov cx, bx
            push si

rect_col:   call draw_pixel
            inc cx
            dec si
            jnz rect_col

            pop si
            inc dx
            dec bp
            jnz rect_row

rect_end:   pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret
		

start:
            ; set graphics mode
            mov ax, 0x0013
            int 0x10

            ; set light blue sky color
            mov ax, 0x1010
            mov bx, 33
            mov dh, 35
            mov ch, 50
            mov cl, 63
            int 0x10

            ; set soft green ground color
            mov ax, 0x1010
            mov bx, 34
            mov dh, 28
            mov ch, 43
            mov cl, 23
            int 0x10

            ; draw light blue sky
            mov ax, 0xA000
            mov es, ax
            xor di, di
            mov al, 33
            mov cx, 32000
            cld
            rep stosb

            ; draw soft green ground
            mov al, 34
            mov cx, 32000
            rep stosb

            ; draw perspective road
            call draw_road

            ; wait for keypress
            mov ah, 0x00
            int 0x16

            ; restore text mode
            mov ax, 0x0003
            int 0x10

            ; exit program
            mov ax, 0x4c00
            int 0x21

