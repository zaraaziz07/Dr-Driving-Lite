
; Dr. Driving Lite - Phase 1
[org 0x0100]
jmp start

COL_ORANGE  equ 35
COL_DASH    equ 36
COL_FUEL    equ 37
COL_TIMERED equ 38
COL_HUB     equ 39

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
		
		set_colors:
            push ax
            push bx
            push cx
            push dx
            push si
            push di

            mov si, color_table
            mov di, 4                 

setcol_next:
            mov ax, 0x1010
            mov bl, [si]              
            mov bh, 0
            mov dh, [si+1]             
            mov ch, [si+2]             
            mov cl, [si+3]             
            int 0x10
            add si, 4                 
            dec di
            jnz setcol_next

            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret
			
			draw_bonnet:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            mov cx, 0                   ; cx = x, first column

bon_col:    mov ax, cx
            cmp ax, 160
            jae bon_right
            mov bx, 160
            sub bx, ax                  ; left half:  bx = 160 - x
            jmp bon_sq
bon_right:  mov bx, ax
            sub bx, 160                 ; right half: bx = x - 160

bon_sq:     mov ax, bx
            mul bx                      ; dx:ax = bx * bx
            xor dx, dx                  ; zero upper half before DIV
            mov bx, 1067
            div bx                      ; ax = (x-160)^2 / 1067   (0..23)
            add ax, 143                 ; ax = top y of this column

            mov dx, ax                  ; DX = y
            mov bp, 167
            sub bp, ax                  ; BP = height = 167 - top
            mov bx, cx                  ; BX = x
            mov si, 1                   ; width = 1 pixel (a vertical line)
            mov al, COL_ORANGE
            call draw_rect

            inc cx
            cmp cx, 320
            jne bon_col

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

draw_dashboard:
            push ax
            push bx
            push dx
            push si
            push bp

            mov bx, 0
            mov dx, 167
            mov si, 320
            mov bp, 33
            mov al, COL_DASH
            call draw_rect

            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret
			
; draw dashed white lane markings
draw_lanes:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp

            mov dx, 105
            mov si, 150
            mov di, 170
            xor bp, bp

lane_row:
            ; decide where to draw dashes
            cmp dx, 110
            jb lane_skip

            cmp dx, 120
            jb lane_draw

            cmp dx, 130
            jb lane_skip

            cmp dx, 144
            jb lane_draw

            cmp dx, 154
            jb lane_skip

            cmp dx, 168
            jb lane_draw

            jmp lane_skip

lane_draw:
            mov al, 15

            ; left lane divider - 2 pixels thick
            mov cx, si
            call draw_pixel
            inc cx
            call draw_pixel

            ; right lane divider - 2 pixels thick
            mov cx, di
            call draw_pixel
            inc cx
            call draw_pixel

lane_skip:
            ; move lines gradually outward
            add bp, 2
            cmp bp, 3
            jb lane_continue

            sub bp, 3
            dec si
            inc di

lane_continue:
            inc dx
            cmp dx, 170
            jne lane_row

            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; draw three stationary traffic cars
draw_traffic:
            push ax
            push bx
            push dx
            push si
            push bp

            ; left traffic car - red
            mov bx, 110
            mov dx, 117
            mov si, 18
            mov bp, 17
            mov al, 4
            call draw_rect

            ; middle traffic car - blue
            mov bx, 149
            mov dx, 124
            mov si, 22
            mov bp, 16
            mov al, 1
            call draw_rect

            ; right traffic car - green
            mov bx, 190
            mov dx, 117
            mov si, 13
            mov bp, 13
            mov al, 2
            call draw_rect

            pop bp
            pop si
            pop dx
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
			
			call set_colors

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

            ; draw three lanes
            call draw_lanes

			;draw traffic
			call draw_traffic
			
            ; draw bonnet and dashboard
            call draw_bonnet
            call draw_dashboard

            ; wait for keypress
            mov ah, 0x00
            int 0x16

            ; restore text mode
            mov ax, 0x0003
            int 0x10

            ; exit program
            mov ax, 0x4c00
            int 0x21
color_table:
            db 35, 58, 30,  8          
            db 36,  9,  9, 11         
            db 37, 15, 50, 24          
            db 38, 56, 17, 10         
