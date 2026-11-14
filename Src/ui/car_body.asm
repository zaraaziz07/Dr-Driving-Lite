
; Dr. Driving Lite - Car Body

draw_car_body:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp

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
            mov bx, 0
            mov dx, 170
            mov si, 320
            mov bp, 30
            mov al, 0
            call fill_rect

            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret
