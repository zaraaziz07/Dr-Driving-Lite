
; Dr. Driving Lite - Traffic Cars

draw_traffic:
            push ax
            push bx
            push dx
            push si
            push bp

            ; draw first traffic car - red
            mov bx, 110
            mov dx, 118
            mov si, 18
            mov bp, 18
            mov al, 4
            call fill_rect

            ; draw second traffic car - blue
            mov bx, 148
            mov dx, 133
            mov si, 23
            mov bp, 17
            mov al, 1
            call fill_rect

            ; draw third traffic car - green
            mov bx, 195
            mov dx, 117
            mov si, 12
            mov bp, 13
            mov al, 2
            call fill_rect

            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret
