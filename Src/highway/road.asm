
; Dr. Driving Lite - Road and Lane Markings

draw_road:  push ax
            push bx
            push cx
            push dx
            push si
            push di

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

            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret
