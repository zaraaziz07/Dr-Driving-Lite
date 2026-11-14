
; Dr. Driving Lite - Video Functions

; initialize row address table
init_rowtab:
            push ax
            push cx
            push di

            xor ax, ax
            mov di, rowtab
            mov cx, 200

nextrow:    mov [di], ax
            add ax, 320
            add di, 2
            loop nextrow

            pop di
            pop cx
            pop ax
            ret

; draw a pixel
; CX = x, DX = y, AL = color
put_pixel:  cmp cx, 320
            jae pixelend

            cmp dx, 200
            jae pixelend

            push ax
            push bx
            push di
            push es

            mov bx, dx
            shl bx, 1
            mov di, [rowtab+bx]
            add di, cx

            mov bx, 0xA000
            mov es, bx
            mov [es:di], al

            pop es
            pop di
            pop bx
            pop ax

pixelend:   ret

; draw a filled rectangle
; BX = x, DX = y
; SI = width, BP = height, AL = color
fill_rect:  push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            push es

            cmp si, 0
            je rectend

            cmp bp, 0
            je rectend

            push ax
            mov ax, 0xA000
            mov es, ax
            pop ax

            cld

rectrow:    mov di, dx
            shl di, 1
            mov di, [rowtab+di]
            add di, bx

            mov cx, si
            rep stosb

            inc dx
            dec bp
            jnz rectrow

rectend:    pop es
            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; draw horizontal line
; BX = x, DX = y, CX = length, AL = color
hline:      push si
            push bp

            mov si, cx
            mov bp, 1
            call fill_rect

            pop bp
            pop si
            ret

; draw vertical line
; BX = x, DX = y, CX = length, AL = color
vline:      push si
            push bp

            mov si, 1
            mov bp, cx
            call fill_rect

            pop bp
            pop si
            ret

rowtab:     times 200 dw 0
