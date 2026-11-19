; Dr. Driving Lite - Phase 1
[org 0x0100]
jmp start

COL_ORANGE  equ 35
COL_DASH    equ 36
COL_FUEL    equ 37
COL_TIMERED equ 38
COL_HUB     equ 39

WHEEL_X     equ 300
WHEEL_Y     equ 178
HUB_R2      equ 121
RING_IN2    equ 1225
RING_OUT2   equ 1764


; draw perspective road
draw_road:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp

            mov ax, 0x0C08
            xor bx, bx
            mov dx, 86
            mov si, 150
            mov di, 170
            xor bp, bp

roadrow:
            mov cx, si

roadcol:
            int 0x10
            inc cx
            cmp cx, di
            jne roadcol

            ; widen road gradually
            dec si
            inc di
            inc bp

            cmp bp, 3
            jne roadnext

            dec si
            inc di
            xor bp, bp

roadnext:
            inc dx
            cmp dx, 167
            jne roadrow

            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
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
			

; draw smooth white road boundaries
draw_road_edges:
            push ax
            push cx
            push dx
            push si
            push di
            push bp

            mov dx, 86
            mov si, 150
            mov di, 169
            xor bp, bp

edge_row:
            ; white boundary on both sides
            mov al, 15
            mov cx, si
            call draw_pixel

            mov cx, di
            call draw_pixel

            ; make nearer boundaries wider
            cmp dx, 125
            jb edge_far

            mov cx, si
            inc cx
            call draw_pixel

            mov cx, di
            dec cx
            call draw_pixel

            ; smooth inner edges over road
            mov al, 54
            mov cx, si
            add cx, 2
            call draw_pixel

            mov cx, di
            sub cx, 2
            call draw_pixel
            jmp edge_grass

edge_far:
            ; thin distant boundaries
            mov al, 54

            mov cx, si
            inc cx
            call draw_pixel

            mov cx, di
            dec cx
            call draw_pixel

edge_grass:
            ; blend outer edges with grass
            mov al, 55
            cmp bp, 2
            jne edge_outer
            mov al, 57

edge_outer:
            mov cx, si
            dec cx
            call draw_pixel

            mov cx, di
            inc cx
            call draw_pixel

            ; exactly match draw_road perspective
            dec si
            inc di
            inc bp

            cmp bp, 3
            jne edge_advance

            dec si
            inc di
            xor bp, bp

edge_advance:
            inc dx
            cmp dx, 167
            je edges_done
            jmp edge_row

edges_done:
            pop bp
            pop di
            pop si
            pop dx
            pop cx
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
            mov di, 26             ; number of rows in color_table

setcol_next:
            mov ax, 0x1010
            mov bl, [si]                ; colour index
            mov bh, 0
            mov dh, [si+1]              ; red
            mov ch, [si+2]              ; green
            mov cl, [si+3]              ; blue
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
            push di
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
            xor dx, dx
            mov bx, 1067
            div bx                      ; ax = quotient, dx = remainder
            add ax, 143
            mov di, ax                  ; di = row of the edge pixel
            mov si, dx                  ; si = remainder (0..1066)

            cmp si, 133
            jb bon_fill                 ; fully covered: no blending
            cmp si, 933
            jae bon_next_row            ; almost empty: start one row lower

            ; read the background colour under the edge pixel
            mov dx, di
            mov ah, 0x0D                ; BIOS: read pixel (cx = x, dx = y)
            mov bh, 0
            int 0x10                    ; al = background colour

            mov bl, 40                  ; shades over road: 40, 41, 42
            cmp al, 34
            jne bon_level
            mov bl, 43                  ; shades over grass: 43, 44, 45
bon_level:  mov al, bl                  ; start with the 75% shade
            cmp si, 400
            jb bon_plot
            inc al                      ; 50% shade
            cmp si, 667
            jb bon_plot
            inc al                      ; 25% shade
bon_plot:   mov dx, di
            call draw_pixel             ; cx = x, dx = y, al = shade

bon_next_row:
            inc di                      ; solid orange starts one row lower

bon_fill:   mov dx, di                  ; fill from the edge down to y = 167
            mov bp, 167
            sub bp, di                  ; height
            mov bx, cx
            mov si, 1
            mov al, COL_ORANGE
            call draw_rect

            inc cx
            cmp cx, 320
            jne bon_col

            pop bp
            pop di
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



; draw straight white perspective lane markings
draw_lanes:
            push ax
            push cx
            push dx
            push si
            push di
            push bp

            mov dx, 86
            mov si, 156
            mov di, 163
            xor bp, bp

lane_row:
            ; first distant dash
            cmp dx, 97
            jb lane_gap

            cmp dx, 107
            jb lane_draw

            ; second dash
            cmp dx, 111
            jb lane_gap

            cmp dx, 124
            jb lane_draw

            ; third longer dash
            cmp dx, 128
            jb lane_gap

            cmp dx, 143
            jb lane_draw

lane_gap:
            jmp lane_advance

lane_draw:
            ; solid white centre
            mov al, 15

            mov cx, si
            call draw_pixel

            mov cx, di
            call draw_pixel

            ; middle and near dashes are wider
            cmp dx, 111
            jb lane_soft

            mov cx, si
            inc cx
            call draw_pixel

            mov cx, di
            dec cx
            call draw_pixel

            ; nearest dash is widest
            cmp dx, 128
            jb lane_soft

            mov cx, si
            dec cx
            call draw_pixel

            mov cx, di
            inc cx
            call draw_pixel

lane_soft:
            ; blend the outside edges over road
            mov al, 56

            mov cx, si
            cmp dx, 128
            jb lane_left_soft
            dec cx

lane_left_soft:
            dec cx
            call draw_pixel

            mov cx, di
            cmp dx, 128
            jb lane_right_soft
            inc cx

lane_right_soft:
            inc cx
            call draw_pixel

lane_advance:
            ; lane slope follows road widening
            add bp, 4

            cmp bp, 9
            jb lane_next

            sub bp, 9
            dec si
            inc di

lane_next:
            inc dx
            cmp dx, 143
            je lanes_done
            jmp lane_row

lanes_done:
            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop ax
            ret

; draw smooth stationary traffic cars
draw_traffic:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            ; BLUE CAR BODY
            mov al, 52

            ; rounded upper edge
            mov bx, 132
            mov dx, 96
            mov si, 25
            mov bp, 1
            call draw_rect

            mov bx, 130
            mov dx, 97
            mov si, 29
            mov bp, 1
            call draw_rect

            ; main body
            mov bx, 129
            mov dx, 98
            mov si, 31
            mov bp, 16
            call draw_rect

            ; rounded bottom edge
            mov bx, 130
            mov dx, 114
            mov si, 29
            mov bp, 1
            call draw_rect

            mov bx, 132
            mov dx, 115
            mov si, 25
            mov bp, 1
            call draw_rect

            ; softer blue corners
            mov al, 59
            mov dx, 96
            mov cx, 131
            call draw_pixel
            mov cx, 157
            call draw_pixel

            mov dx, 97
            mov cx, 129
            call draw_pixel
            mov cx, 159
            call draw_pixel

            mov dx, 114
            mov cx, 129
            call draw_pixel
            mov cx, 159
            call draw_pixel

            mov dx, 115
            mov cx, 131
            call draw_pixel
            mov cx, 157
            call draw_pixel

            ; large dark rear window
            mov bx, 134
            mov dx, 99
            mov si, 21
            mov bp, 8
            mov al, 58
            call draw_rect
			
            ; left taillight
            mov bx, 130
            mov dx, 109
            mov si, 5
            mov bp, 4
            mov al, 12
            call draw_rect

            ; right taillight
            mov bx, 154
            call draw_rect


            ; TEAL CAR BODY
            mov al, 53

            ; rounded upper edge
            mov bx, 176
            mov dx, 91
            mov si, 14
            mov bp, 1
            call draw_rect

            mov bx, 175
            mov dx, 92
            mov si, 16
            mov bp, 1
            call draw_rect

            ; main body
            mov bx, 174
            mov dx, 93
            mov si, 18
            mov bp, 7
            call draw_rect

            ; rounded bottom edge
            mov bx, 175
            mov dx, 100
            mov si, 16
            mov bp, 1
            call draw_rect

            ; softer teal corners
            mov al, 60
            mov dx, 91
            mov cx, 175
            call draw_pixel
            mov cx, 190
            call draw_pixel

            mov dx, 92
            mov cx, 174
            call draw_pixel
            mov cx, 191
            call draw_pixel

            mov dx, 100
            mov cx, 174
            call draw_pixel
            mov cx, 191
            call draw_pixel

            ; large rear window
            mov bx, 177
            mov dx, 94
            mov si, 12
            mov bp, 4
            mov al, 58
            call draw_rect

            ; left taillight
            mov bx, 175
            mov dx, 98
            mov si, 3
            mov bp, 2
            mov al, 12
            call draw_rect
			
            ; right taillight
            mov bx, 188
            call draw_rect

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

print_str:
            push bp
            mov bp, sp
            push ax
            push bx
            push dx
            push si
            push di

            cld
            mov dh, [bp+8]              ; row
            mov dl, [bp+6]              ; column
            mov si, [bp+10]             ; address of the string
            mov di, [bp+4]              ; colour
            mov ah, 0x02                ; set cursor position
            mov bh, 0
            int 0x10

ps_next:    lodsb                       ; al = next character
            cmp al, 0
            je ps_done
            mov ah, 0x0E                ; print one character
            mov bx, di                  ; bl = colour, bh = 0
            int 0x10
            jmp ps_next

ps_done:    pop di
            pop si
            pop dx
            pop bx
            pop ax
            pop bp
            ret 8


; print a number (printnum algorithm from the notes: divide by 10,
; push the digits, pop them back in the right order)
;   push number / push min digits / push row / push col / push colour
;   call print_num          (min digits 3 turns 78 into 078)
print_num:
            push bp
            mov bp, sp
            push ax
            push bx
            push cx
            push dx
            push si
            push di

            mov si, [bp+4]              ; colour
            mov di, [bp+10]             ; minimum number of digits
            mov cx, [bp+12]             ; the number
            mov dh, [bp+8]              ; row
            mov dl, [bp+6]              ; column
            mov ah, 0x02
            mov bh, 0
            int 0x10                    ; place the cursor

            mov ax, cx                  ; ax = number
            mov bx, 10
            xor cx, cx                  ; digit counter

pn_digit:   xor dx, dx
            div bx                      ; ax = quotient, dx = digit
            add dl, 0x30                ; digit -> ASCII
            push dx
            inc cx
            cmp ax, 0
            jne pn_digit

pn_pad:     cmp cx, di                  ; fewer digits than wanted?
            jae pn_show
            mov dx, 0x30                ; add a leading '0'
            push dx
            inc cx
            jmp pn_pad

pn_show:    pop ax                      ; al = ASCII digit
            mov ah, 0x0E
            mov bx, si                  ; colour
            push cx
            int 0x10
            pop cx
            loop pn_show

            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            pop bp
            ret 10


; digital speed box with the fixed value 078 km/h
draw_speedbox:
            push ax
            push bx
            push dx
            push si
            push bp

            mov bx, 97                  ; light grey border
            mov dx, 174
            mov si, 60
            mov bp, 23
            mov al, 7
            call draw_rect

            mov bx, 99                  ; black inside
            mov dx, 176
            mov si, 56
            mov bp, 19
            mov al, 0
            call draw_rect

            push word 78                ; number
            push word 3                 ; at least 3 digits -> 078
            push word 22                ; row
            push word 14                ; column
            push word 14                ; yellow
            call print_num

            push word str_kmh
            push word 23
            push word 14
            push word 15                ; white
            call print_str

            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret


; half-full fuel bar with the labels FUEL, E and F
draw_fuelbar:
            push ax
            push bx
            push dx
            push si
            push bp

            mov bx, 174                 ; light grey border
            mov dx, 179
            mov si, 60
            mov bp, 11
            mov al, 7
            call draw_rect

            mov bx, 176                 ; black inside
            mov dx, 181
            mov si, 56
            mov bp, 7
            mov al, 0
            call draw_rect

            mov bx, 176                 ; green = exactly half (28 of 56)
            mov dx, 181
            mov si, 28
            mov bp, 7
            mov al, COL_FUEL
            call draw_rect

            push word str_fuel
            push word 21
            push word 22
            push word 15
            call print_str

            push word str_e
            push word 24
            push word 22
            push word 15
            call print_str

            push word str_f
            push word 24
            push word 29
            push word 15
            call print_str

            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret


; fixed time bar on the left side with the label "Time"
draw_timebar:
            push ax
            push bx
            push dx
            push si
            push bp

            mov bx, 8                   ; black track
            mov dx, 21
            mov si, 6
            mov bp, 120
            mov al, 0
            call draw_rect

            mov bx, 8                   ; red part, from the bottom up
            mov dx, 74
            mov si, 6
            mov bp, 67
            mov al, COL_TIMERED
            call draw_rect

            push word str_time
            push word 1
            push word 0
            push word 15
            call print_str

            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret


; steering wheel on the right: a black ring, two spokes and a grey hub.
; A pixel is on the ring if its squared distance from the centre is
; between RING_IN2 and RING_OUT2, on the hub if it is <= HUB_R2.

draw_wheel:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            mov bx, 266
            mov dx, 176
            mov si, 54
            mov bp, 5
            mov al, 0
            call draw_rect

            mov dx, 136

wheel_row:  mov cx, 258

wheel_col:  push dx
            mov ax, cx
            sub ax, WHEEL_X
            imul ax
            mov si, ax
            pop dx

            push dx
            mov ax, dx
            sub ax, WHEEL_Y
            imul ax
            add ax, si
            mov bp, ax
            pop dx

            cmp bp, HUB_R2
            jbe wheel_hub

            cmp bp, RING_IN2
            jb wheel_inner_edge

            cmp bp, RING_OUT2
            jbe wheel_solid

            cmp bp, 1849
            jbe wheel_outer_edge
            jmp wheel_next

wheel_inner_edge:
            cmp bp, 1156
            jb wheel_next

            mov ah, 0x0D
            mov bh, 0
            int 0x10

            cmp bp, 1179
            jb wheel_inner_light
            cmp bp, 1202
            jb wheel_inner_medium

            cmp al, 34
            jne wheel_inner_dark_dash
            mov al, 48
            jmp wheel_plot

wheel_inner_dark_dash:
            mov al, 51
            jmp wheel_plot

wheel_inner_light:
            cmp al, 34
            jne wheel_inner_light_dash
            mov al, 46
            jmp wheel_plot

wheel_inner_light_dash:
            mov al, 49
            jmp wheel_plot

wheel_inner_medium:
            cmp al, 34
            jne wheel_inner_medium_dash
            mov al, 47
            jmp wheel_plot

wheel_inner_medium_dash:
            mov al, 50
            jmp wheel_plot

wheel_outer_edge:
            mov ah, 0x0D
            mov bh, 0
            int 0x10

            cmp bp, 1785
            jbe wheel_outer_dark
            cmp bp, 1806
            jbe wheel_outer_medium

            cmp al, 34
            jne wheel_outer_light_dash
            mov al, 46
            jmp wheel_plot

wheel_outer_light_dash:
            mov al, 49
            jmp wheel_plot

wheel_outer_medium:
            cmp al, 34
            jne wheel_outer_medium_dash
            mov al, 47
            jmp wheel_plot

wheel_outer_medium_dash:
            mov al, 50
            jmp wheel_plot

wheel_outer_dark:
            cmp al, 34
            jne wheel_outer_dark_dash
            mov al, 48
            jmp wheel_plot

wheel_outer_dark_dash:
            mov al, 51
            jmp wheel_plot

wheel_solid:
            mov al, 0
            jmp wheel_plot

wheel_hub:  mov al, COL_HUB

wheel_plot: call draw_pixel

wheel_next: inc cx
            cmp cx, 320
            jne wheel_col

            inc dx
            cmp dx, 200
            jne wheel_row

            pop bp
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
			
			call set_colors

            ; draw light blue sky
            mov ax, 0xA000
            mov es, ax
            xor di, di
            mov al, 33
            mov cx, 27520
            cld
            rep stosb

            ; draw soft green ground
            mov al, 34
            mov cx, 36480
            rep stosb
			
			; draw perspective road
			call draw_road

			; draw road boundaries	
			call draw_road_edges

			; draw three lanes
			call draw_lanes
			
			; draw traffic cars
            call draw_traffic
			
            ; draw bonnet and dashboard
            call draw_bonnet
            call draw_dashboard
			call draw_speedbox
            call draw_fuelbar
            call draw_timebar
            call draw_wheel   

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
            db 35, 58, 30,  8           ; orange (bonnet)
            db 36,  9,  9, 11           ; dashboard dark grey
            db 37, 15, 50, 24           ; fuel green
            db 38, 56, 17, 10           ; time-bar red
            db 39, 17, 17, 20           ; wheel hub grey
            db 40, 49, 28, 11           ; bonnet 75% over road
            db 41, 40, 26, 15           ; bonnet 50% over road
            db 42, 30, 23, 18           ; bonnet 25% over road
            db 43, 51, 33, 12           ; bonnet 75% over grass
            db 44, 43, 37, 16           ; bonnet 50% over grass
            db 45, 36, 40, 19           ; bonnet 25% over grass
            db 46, 21, 32, 17
            db 47, 14, 22, 12
            db 48,  7, 11,  6
            db 49,  7,  7,  8
            db 50,  5,  5,  6
            db 51,  2,  2,  3
			db 52,  9, 24, 50    ; traffic blue
			db 53,  5, 36, 35    ; traffic teal green
			db 54, 49, 49, 49    ; 2/3 white over road
            db 55, 40, 50, 36    ; 1/3 white over grass
            db 56, 35, 35, 35    ; 1/3 white over road
            db 57, 51, 56, 50    ; 2/3 white over grass
			db 58,  7, 17, 29    ; dark blue car windows
            db 59, 14, 23, 36    ; blended blue edges
            db 60, 13, 29, 28    ; blended teal edges

str_kmh:    db 'km/h', 0
str_fuel:   db 'FUEL', 0
str_e:      db 'E', 0
str_f:      db 'F', 0
str_time:   db 'Time', 0