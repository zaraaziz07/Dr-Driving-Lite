; Dr. Driving Lite - Final Phase 3 (Highway + first-person Parking)
[org 0x0100]
jmp start

COL_ORANGE  equ 35
COL_DASH    equ 36
COL_FUEL    equ 37
COL_TIMERED equ 38
COL_HUB     equ 39
COL_GOLD    equ 61

WHEEL_X     equ 300
WHEEL_Y     equ 178
HUB_R2      equ 121
RING_IN2    equ 1225
RING_OUT2   equ 1764

HIT_Y1       equ 114            ; blue car is "near" from this y
HIT_Y2       equ 109            ; teal car, same moment (its y is 5 less)
HIT_PENALTY  equ 50

DIST_DIV     equ 30             ; speed units needed for 1 metre (bigger = slower)
SCORE_PER_M  equ 5              ; score gained per metre

SENSOR_RED     equ 10           ; gap in pixels: this close or less = red
SENSOR_YELLOW  equ 24           ; this close or less = yellow

DASH_P    equ 600               ; world length of the dash pattern
DASH_GAP  equ 150               ; distance between dashes (4 dashes)
DASH_LEN  equ 70                ; length of one dash
TREE_P    equ 636               ; world length of the tree pattern
TREE_GAP  equ 106               ; distance between trees (6 trees)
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
            call draw_pixel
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
			

; draw pixels with traffic perspective
draw_pixel:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push es

            cmp byte [car_drawing], 0
            je pixel_projected

            push ax

            ; get car scale
            xor bh, bh
            mov bl, [car_scale]

           
            ; calculate horizontal position
            push dx

            mov ax, cx
            sub ax, [car_source_x]
            mul bx
            shr ax, 1
            shr ax, 1
            shr ax, 1
            add ax, [car_target_x]
            mov cx, ax

            pop dx

            ; calculate vertical position

            mov ax, dx
            sub ax, [car_source_y]
            mul bx
            shr ax, 1
            shr ax, 1
            shr ax, 1
            add ax, [car_target_y]
            mov dx, ax

            pop ax


pixel_projected:
            ; Parking uses a first-person view: move the scenery instead of
            ; drawing a yellow car in front of the windshield.
            cmp byte [parking_camera_mode], 0
            je pixel_camera_done

            mov si, [parking_x]
            sub si, 154                ; starting player x
            sar si, 1                  ; gentle horizontal camera movement
            sub cx, si

            mov si, 140                ; starting player y
            sub si, [parking_y]
            sar si, 1                  ; keep the P bay visible near success
            sar si, 1
            add dx, si

            ; scenery stays above the bonnet / dashboard
            cmp dx, 66
            jb pixel_camera_clip
            cmp dx, 143
            jb pixel_camera_done
pixel_camera_clip:
            jmp pixel_end

pixel_camera_done:
            cmp cx, 320
            jae pixel_end

            mov bl, al

            ; Parking camera frames are prepared in RAM before display.
            cmp byte [parking_buffer_mode], 0
            je pixel_not_parking_buffer
            cmp dx, 66
            jb pixel_end
            cmp dx, 143
            jae pixel_end
            mov ax, dx
            sub ax, 66
            mov di, 320
            mul di
            add ax, cx
            add ax, traffic_frame
            mov di, ax
            push cs
            pop es
            mov [es:di], bl
            jmp pixel_end

pixel_not_parking_buffer:

            ; choose traffic buffer or screen
            cmp byte [car_buffer_mode], 0
            je pixel_screen

            cmp dx, 86
            jb pixel_end

            cmp dx, 143
            jae pixel_end
			
			
            sub dx, 86
            push dx

            mov ax, dx
            mov di, 320
            mul di
            add ax, cx
            add ax, traffic_frame
            mov di, ax

            pop dx

            push cs
            pop es
            mov [es:di], bl

            mov si, 56
            jmp pixel_extra
pixel_screen:
            cmp dx, 200
            jae pixel_end

            mov ax, dx
            mov di, 320
            mul di
            add ax, cx
            mov di, ax

            mov ax, 0xA000
            mov es, ax
            mov [es:di], bl
			mov si, 199

pixel_extra:
            ; fill gaps when traffic cars grow
            cmp byte [car_drawing], 0
            je pixel_end

            cmp byte [car_scale], 8
            jbe pixel_end

            ; fill the next column
            cmp cx, 319
            jae pixel_next_row
            mov [es:di+1], bl

pixel_next_row:
            ; fill the next row if it is available
            cmp dx, si
            jae pixel_end

            add di, 320
            mov [es:di], bl

            cmp cx, 319
            jae pixel_end
            mov [es:di+1], bl

pixel_end:
            pop es
            pop di
            pop si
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

            ; Fast VRAM rectangles for Parking only.
            ; Highway keeps the original per-pixel drawing path.
            cmp byte [game_mode], 2
            jne rect_row
            cmp byte [car_drawing], 0
            jne rect_row
            cmp byte [car_buffer_mode], 0
            jne rect_row
            call parking_fast_rect
            jmp rect_end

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
		

; Fast filled rectangle for Parking (8086 real-mode A000 video memory).
; Input: BX=x, DX=y, SI=width, BP=height, AL=palette colour.
; When the parking camera is active, translate the scene coordinates
; and clip all scenery above the fixed orange bonnet.
parking_fast_rect:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            push es

            cmp byte [parking_camera_mode], 0
            je park_fr_xclip

            mov di, [parking_x]
            sub di, 154
            sar di, 1
            sub bx, di

            mov di, 140
            sub di, [parking_y]
            sar di, 1
            sar di, 1
            add dx, di

park_fr_xclip:
            ; Clamp horizontally to the 320-pixel display.
            cmp bx, 0
            jge park_fr_xpositive
            add si, bx
            xor bx, bx
park_fr_xpositive:
            cmp bx, 320
            jl park_fr_xvisible
            jmp park_fr_done
park_fr_xvisible:
            mov di, 320
            sub di, bx
            cmp si, di
            jle park_fr_xready
            mov si, di
park_fr_xready:
            cmp si, 0
            jg park_fr_width_ok
            jmp park_fr_done
park_fr_width_ok:

            ; Camera scenery is allowed only on lines 66..142.
            cmp byte [parking_camera_mode], 0
            je park_fr_normal_y
            cmp dx, 66
            jge park_fr_camera_top_ok
            mov di, 66
            sub di, dx
            sub bp, di
            mov dx, 66
park_fr_camera_top_ok:
            mov di, 143
            jmp park_fr_y_upper

park_fr_normal_y:
            cmp dx, 0
            jge park_fr_y_positive
            add bp, dx
            xor dx, dx
park_fr_y_positive:
            mov di, 200

park_fr_y_upper:
            cmp dx, di
            jge park_fr_done
            sub di, dx
            cmp bp, di
            jle park_fr_height_ok
            mov bp, di
park_fr_height_ok:
            cmp bp, 0
            jle park_fr_done

            ; Screen: 320*y+x. Staging: traffic_frame+320*(y-66)+x.
            push ax
            mov ax, dx
            cmp byte [parking_buffer_mode], 0
            je park_fr_offset_done
            sub ax, 66
park_fr_offset_done:
            mov di, 320
            mul di
            add ax, bx
            cmp byte [parking_buffer_mode], 0
            je park_fr_screen
            add ax, traffic_frame
            mov di, ax
            push cs
            pop es
            jmp park_fr_output_ready
park_fr_screen:
            mov di, ax
            mov ax, 0xA000
            mov es, ax
park_fr_output_ready:
            pop ax
            mov bx, si
            mov si, bp
            cld

park_fr_row:
            mov cx, bx
            rep stosb
            add di, 320
            sub di, bx
            dec si
            jnz park_fr_row

park_fr_done:
            pop es
            pop bp
            pop di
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
            mov di, 29             ; number of rows in color_table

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


; draw three parked cars, as required for Phase 3
draw_parked_cars:
            push ax
            push bx
            push dx
            push si
            push bp

            ; large white car on the left
            mov bx, 68
            mov dx, 85
            mov si, 42
            mov bp, 30
            mov al, 15
            call draw_rect

            mov bx, 72
            mov dx, 82
            mov si, 34
            mov bp, 3
            call draw_rect

            mov bx, 74
            mov dx, 89
            mov si, 30
            mov bp, 12
            mov al, 58
            call draw_rect

            mov bx, 68
            mov dx, 110
            mov si, 42
            mov bp, 5
            mov al, 7
            call draw_rect

            mov bx, 69
            mov dx, 107
            mov si, 8
            mov bp, 6
            mov al, 12
            call draw_rect
            mov bx, 101
            call draw_rect

            ; small distant red car
            mov bx, 116
            mov dx, 89
            mov si, 22
            mov bp, 16
            mov al, 12
            call draw_rect

            mov bx, 118
            mov dx, 87
            mov si, 18
            mov bp, 2
            call draw_rect

            mov bx, 119
            mov dx, 92
            mov si, 16
            mov bp, 7
            mov al, 58
            call draw_rect

            mov bx, 118
            mov dx, 101
            mov si, 5
            mov bp, 2
            mov al, COL_ORANGE
            call draw_rect
            mov bx, 132
            call draw_rect

            ; large red car on the right
            mov bx, 214
            mov dx, 83
            mov si, 48
            mov bp, 31
            mov al, 12
            call draw_rect

            mov bx, 217
            mov dx, 81
            mov si, 42
            mov bp, 2
            call draw_rect

            mov bx, 220
            mov dx, 87
            mov si, 36
            mov bp, 15
            mov al, 58
            call draw_rect

            mov bx, 214
            mov dx, 110
            mov si, 48
            mov bp, 4
            mov al, 4
            call draw_rect

            mov bx, 216
            mov dx, 105
            mov si, 7
            mov bp, 6
            mov al, COL_ORANGE
            call draw_rect
            mov bx, 253
            call draw_rect

            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret


draw_parking_bay:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp

            ; The bay has a narrow far end and a wide near end.
            ; Logical coordinates: top at y=101, bottom at y=125.
            ; The camera only changes the drawing, not these coordinates.
            mov bx, 143
            mov di, 177
            mov dx, 101
            xor cx, cx

bay_row:
            mov si, di
            sub si, bx
            inc si
            mov bp, 1
            mov al, 63                   ; green fill
            call draw_rect

            push cx
            mov al, 15                   ; thin white bay sides
            mov cx, bx
            call draw_pixel
            mov cx, di
            call draw_pixel
            pop cx

            ; Widen on three out of every four rows.
            inc cx
            test cl, 3
            jz bay_next
            dec bx
            inc di

bay_next:
            inc dx
            cmp dx, 126
            jb bay_row

            mov bx, 143
            mov dx, 100
            mov si, 35
            mov bp, 1
            mov al, 15
            call draw_rect

            ; P is painted on the parking bay.
            mov si, str_parking_p
            mov bx, 156
            mov dx, 109
            mov al, 15
            mov ah, 2
            mov cl, 0
            call draw_text

            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

draw_parking_lot:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            push es

            mov byte [parking_camera_mode], 0
            mov ax, 0xA000
            mov es, ax
            xor di, di
            cld

            ; Figure 2 composition: sky, grass, asphalt.
            mov al, 33                  ; sky y=0..65
            mov cx, 21120
            rep stosb

            mov al, 34                  ; grass y=66..86
            mov cx, 6720
            rep stosb

            mov al, 62                  ; asphalt y=87..199
            mov cx, 36160
            rep stosb

            ; Draw lot obstacles relative to the moving first-person camera.
            mov byte [parking_camera_mode], 1
            call draw_parking_bay
            call draw_parked_cars
            mov byte [parking_camera_mode], 0

            ; Bonnet and instruments never move with the camera.
            call draw_bonnet
            call draw_dashboard

            pop es
            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret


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
       
            ; blue car position in lane 1
            mov byte [car_drawing], 1

            mov ax, [car1_y]
            sub ax, 96
            mov si, ax

            ; increase size as car approaches
            mov byte [car_scale], 5
            cmp si, 9
            jb blue_scale_done

            mov byte [car_scale], 6
            cmp si, 18
            jb blue_scale_done

            mov byte [car_scale], 7

blue_scale_done:
            ; move left as road becomes wider
            mov ax, 120
            sub ax, si
            mov [car_target_x], ax

            ; place car lower on road
            mov ax, [car1_y]
            add ax, 14
            mov [car_target_y], ax

            mov word [car_source_x], 129
            mov word [car_source_y], 96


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

            ; teal car position in lane 3
            mov ax, [car2_y]
            sub ax, 91
            mov si, ax

            ; increase size as car approaches
            mov byte [car_scale], 8
            cmp si, 9
            jb teal_scale_done

            mov byte [car_scale], 9
            cmp si, 18
            jb teal_scale_done

            mov byte [car_scale], 10

teal_scale_done:
            ; move right as road becomes wider
            mov ax, 173
            add ax, si
            mov [car_target_x], ax

            ; place car lower on road
            mov ax, [car2_y]
            add ax, 14
            mov [car_target_y], ax

            mov word [car_source_x], 174
            mov word [car_source_y], 91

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

            mov byte [car_drawing], 0
            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; digital speed box: gold "078" (2x size) and small "km/h"
draw_speedbox:
            push ax
            push bx
            push cx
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

           mov si, str_speed          ; big gold digits
            mov bx, 115
            mov dx, 177
            mov al, COL_GOLD
            mov ah, 2                   ; scale 2
            mov cl, 0            ; slightly bold
            call draw_text

            mov si, str_kmh             ; tiny km/h under the digits
            mov bx, 120
            mov dx, 189
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret


; half-full fuel bar with tiny labels FUEL, E and F
draw_fuelbar:
            push ax
            push bx
            push cx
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

            mov si, str_fuel            ; FUEL above the bar
            mov bx, 174
            mov dx, 172
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text

            mov si, str_e               ; E under the left end
            mov bx, 175
            mov dx, 192
            call draw_text

            mov si, str_f               ; F under the right end
            mov bx, 231
            mov dx, 192
            call draw_text

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret


; fixed time bar on the left side with the tiny label "Time"
draw_timebar:
            push ax
            push bx
            push cx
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

            mov si, str_time
            mov bx, 4
            mov dx, 12
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text

            pop bp
            pop si
            pop dx
            pop cx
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
			
			
; Parking steering wheel: large black rim, two spokes and grey hub.
; It fits inside the 320x200 screen and does not cover the fuel gauge.
; Scanline rectangles avoid slow pixel-by-pixel BIOS drawing.
draw_parking_wheel:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp

            xor di, di
            mov dx, 126                  ; 73 scanlines: 126..198

park_big_row:
            xor ah, ah
            mov al, [park_wheel_outer+di]
            mov bp, ax                   ; outer radius for current row
            mov al, [park_wheel_inner+di]
            cmp al, 255                  ; no inner hole at top/bottom
            je park_big_full

            xor ah, ah
            mov cx, ax                   ; inner radius
            mov bx, 281
            sub bx, bp                   ; left rim start
            mov si, bp
            sub si, cx                   ; thickness of left rim
            push bp
            mov bp, 1
            mov al, 0
            call draw_rect
            pop bp

            mov bx, 281
            add bx, cx
            inc bx                       ; right rim begins after hole
            mov si, bp
            sub si, cx
            mov bp, 1
            mov al, 0
            call draw_rect
            jmp park_big_spokes

park_big_full:
            mov bx, 281
            sub bx, bp
            mov si, bp
            shl si, 1
            inc si                       ; entire outer chord
            mov bp, 1
            mov al, 0
            call draw_rect

park_big_spokes:
            ; Horizontal spoke joins the central hub to the rim.
            cmp dx, 160
            jb park_big_hub
            cmp dx, 164
            ja park_big_hub
            mov bx, 254
            mov si, 55
            mov bp, 1
            mov al, 0
            call draw_rect

park_big_hub:
            mov al, [park_wheel_hub+di]
            cmp al, 255
            je park_big_next
            xor ah, ah
            mov bx, 281
            sub bx, ax
            mov si, ax
            shl si, 1
            inc si
            mov bp, 1
            mov al, COL_HUB
            call draw_rect

park_big_next:
            inc di
            inc dx
            cmp di, 73
            jne park_big_row

            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; top-left text: white "DIST 420 / 1000 m" and gold "SCORE 4793"
draw_topinfo:
            push ax
            push bx
            push cx
            push dx
            push si

            mov si, str_dist
            mov bx, 24
            mov dx, 5
            mov al, 15
            mov ah, 1
            mov cl, 0              ; bold
            call draw_text

            mov si, str_score
            mov bx, 24
            mov dx, 12
            mov al, COL_GOLD
            mov ah, 1
            mov cl, 0                  ; bold
            call draw_text

            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret


; draw a zero-terminated string with the tiny font
;   SI = string address     BX = x     DX = y (top-left corner)
;   AL = colour             AH = scale (1 = 3x5 pixels, 2 = 6x10 ...)
;   CL = extra width (0 normal, 1 slightly bold)
draw_text:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp

            mov [tx_x], bx
            mov [tx_y], dx
            mov [tx_col], al
            mov [tx_scale], ah
            mov [tx_ex], cl

dt_next:    mov al, [si]
            cmp al, 0
            je dt_done
            inc si
            push si
            call draw_glyph             ; al = character
            pop si

            mov al, [tx_scale]          ; move right by 4*scale + extra
            mov ah, 0
            shl ax, 1
            shl ax, 1
            mov bl, [tx_ex]
            mov bh, 0
            add ax, bx
            add [tx_x], ax
            jmp dt_next

dt_done:    pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret


; draw one character (AL) at [tx_x],[tx_y]
; Each character in font_table = 1 letter + 5 row bytes (3 bits each).
; Every lit bit becomes a small filled rectangle (scale x scale).
draw_glyph:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp

            mov si, font_table
dg_find:    cmp byte [si], 0            ; end of table: unknown char / space
            je dg_done
            cmp [si], al
            je dg_found
            add si, 6
            jmp dg_find

dg_found:   inc si                      ; si -> first row byte
            mov di, si
            mov byte [tx_r], 0

dg_row:     mov bl, [di]                ; the 3 bits of this row
            xor cx, cx                  ; cx = column 0..2

dg_col:     test bl, 4                  ; leftmost pixel of the row lit?
            jz dg_skip
            push bx

            mov al, [tx_scale]
            mov ah, 0
            mov bp, ax                  ; bp = scale = height of the block
            mov ax, cx
            mul bp
            add ax, [tx_x]
            mov bx, ax                  ; bx = x
            mov al, [tx_r]
            mov ah, 0
            mul bp
            add ax, [tx_y]
            mov dx, ax                  ; dx = y
            mov si, bp
            mov al, [tx_ex]
            mov ah, 0
            add si, ax                  ; si = width = scale + extra
            mov al, [tx_col]
            call draw_rect

            pop bx
dg_skip:    shl bl, 1                   ; next pixel moves into bit 2
            inc cx
            cmp cx, 3
            jne dg_col

            inc di
            inc byte [tx_r]
            cmp byte [tx_r], 5
            jne dg_row

dg_done:    pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; update the speed displayed on screen
update_speed_text:
            push ax
            push bx

            mov al, [speed]
            xor ah, ah

            ; find hundreds digit
            mov bl, 100
            div bl

            add al, '0'
            mov [str_speed], al

            ; find tens and units digits
            mov al, ah
            xor ah, ah

            mov bl, 10
            div bl

            add al, '0'
            mov [str_speed+1], al

            add ah, '0'
            mov [str_speed+2], ah

            pop bx
            pop ax
            ret

; show lane and gear in the sky at top right
show_state:
            push ax
            push bx
            push dx
            push si
            push bp

            mov bx, 268                 ; clear old text with sky colour
            mov dx, 3
            mov si, 48
            mov bp, 8
            mov al, 33
            call draw_rect

            mov al, [lane]
            add al, '0'
            mov [str_lane+1], al

            mov al, 'D'
            cmp byte [reversing], 0
            je gear_set
            mov al, 'R'
gear_set:   mov [str_gear], al

            mov si, str_lane
            mov bx, 270
            mov dx, 5
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text

            mov si, str_gear
            mov bx, 298
            call draw_text

            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret

; move traffic toward the player
move_traffic:
            push ax

            ; cars move only when speed is above zero
            cmp byte [speed], 0
            je traffic_done

            ; move both cars downward
            add word [car1_y], 2
            add word [car2_y], 2

            ; repeat when cars get close
            cmp word [car1_y], 122
            jbe traffic_done

            mov word [car1_y], 96
            mov word [car2_y], 91
			mov byte [car1_hit], 0
            mov byte [car2_hit], 0

traffic_done:
            pop ax
            ret


; redraw the complete game screen
draw_scene:
            push ax
            push cx
            push di
            push es

            ; clear screen with sky and grass
            mov ax, 0xA000
            mov es, ax
            xor di, di

            mov al, 33
            mov cx, 27520
            cld
            rep stosb

            mov al, 34
            mov cx, 36480
            rep stosb

            ; draw highway
            call draw_road
            call draw_road_edges
            ; (draw_lanes removed: dashes now scroll)

            ; save the empty road before drawing cars
            call save_road_background

            call redraw_traffic         ; was: call draw_traffic

            ; draw car dashboard and information
            call draw_bonnet
            call draw_dashboard
            call draw_speedbox
            call draw_fuelbar
            call draw_timebar
            call draw_wheel
            call draw_topinfo
            call show_state

            pop es
            pop di
            pop cx
            pop ax
            ret
			
; prepare complete traffic frame before displaying
redraw_traffic:
            push ax
            push cx
            push dx
            push si
            push di
            push ds
            push es

            ; copy empty road to traffic buffer
            mov ax, cs
            mov ds, ax
            mov es, ax

            mov si, road_background
            mov di, traffic_frame

            mov cx, 9120
            cld
            rep movsw

            ; draw both cars into the buffer
            mov byte [car_buffer_mode], 1
            call draw_dashes            ; NEW
            call draw_roadside          ; NEW
            call draw_traffic
            mov byte [car_buffer_mode], 0

            ; copy frame to video memory, columns 0 to 255 only
            ; (keeps the steering wheel untouched)
            mov ax, 0xA000
            mov es, ax

            ; copy columns 32 to 255 only
            ; preserve time bar and steering wheel
            mov si, traffic_frame
            add si, 32
            mov di, 27520
            add di, 32
            mov dx, 57

copy_row:   mov cx, 112
            rep movsw
            add si, 96
            add di, 96
            dec dx
            jnz copy_row

            pop es
            pop ds
            pop di
            pop si
            pop dx
            pop cx
            pop ax
            ret

; save the road without traffic cars
save_road_background:
            push ax
            push cx
            push si
            push di
            push ds
            push es

            mov ax, 0xA000
            mov ds, ax
            mov si, 27520

            push cs
            pop es
            mov di, road_background

            mov cx, 9120
            cld
            rep movsw

            pop es
            pop ds
            pop di
            pop si
            pop cx
            pop ax
            ret

; restore the original road background
restore_road_background:
            push ax
            push cx
            push si
            push di
            push ds
            push es

            push cs
            pop ds
            mov si, road_background

            mov ax, 0xA000
            mov es, ax
            mov di, 27520

            mov cx, 9120
            cld
            rep movsw

            pop es
            pop ds
            pop di
            pop si
            pop cx
            pop ax
            ret


; update only the speedometer digits
draw_speed_digits:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            ; erase previous speed digits
            mov bx, 115
            mov dx, 177
            mov si, 24
            mov bp, 10
            mov al, 0
            call draw_rect

            ; draw updated speed digits
            mov si, str_speed
            mov bx, 115
            mov dx, 177
            mov al, COL_GOLD
            mov ah, 2
            mov cl, 0
            call draw_text

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; move traffic automatically using BIOS timer
traffic_tick:
            push ax
            push cx
            push dx

            ; stop traffic when speed is zero
            cmp byte [speed], 0
            je tick_done

            ; read BIOS timer
            mov ah, 0x00
            int 0x1A

            ; check if 2 timer ticks have passed
            mov ax, dx
            sub ax, [last_tick]
            mov cx, 4                   ; slow: update every 4 ticks
            cmp byte [speed], 40
            jb tick_wait
            mov cx, 3
            cmp byte [speed], 80
            jb tick_wait
            mov cx, 2                   ; fast: update every 2 ticks
tick_wait:  cmp ax, cx
            jb tick_done

            mov [last_tick], dx

            call move_traffic
            call check_collision
            call scroll_step            ; NEW
            call redraw_traffic

tick_done:
            pop dx
            pop cx
            pop ax
            ret
			
; hit test: same lane as a car and car is near the player, once per pass
check_collision:
            push ax

            cmp byte [car1_hit], 0          ; blue car
            jne cc_car2
            mov al, [car1_lane]
            cmp al, [lane]
            jne cc_car2
            cmp word [car1_y], HIT_Y1
            jb cc_car2
            mov byte [car1_hit], 1
            call apply_hit

cc_car2:    cmp byte [car2_hit], 0          ; teal car
            jne cc_done
            mov al, [car2_lane]
            cmp al, [lane]
            jne cc_done
            cmp word [car2_y], HIT_Y2
            jb cc_done
            mov byte [car2_hit], 1
            call apply_hit

cc_done:    pop ax
            ret


; stop the car and take the penalty (score never goes below 0)
apply_hit:
            push ax

            mov byte [speed], 0
            mov byte [reversing], 0

            cmp word [score], HIT_PENALTY
            jae hit_sub
            mov word [score], 0
            jmp hit_show
hit_sub:    sub word [score], HIT_PENALTY

hit_show:   call update_speed_text
            call draw_speed_digits
            call show_state
            call update_score_text
            call draw_score

            pop ax
            ret


; convert [score] into the 4 digits of str_score ("SCORE 0000")
update_score_text:
            push ax
            push bx
            push dx
            push si

            mov ax, [score]
            mov bx, 10
            mov si, 9                       ; last digit position

st_loop:    xor dx, dx
            div bx
            add dl, '0'
            mov [str_score+si], dl
            dec si
            cmp si, 5
            ja st_loop

            pop si
            pop dx
            pop bx
            pop ax
            ret


; erase and redraw only the score text
draw_score:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            ; erase only the four digits
            mov bx, 48
            mov dx, 12
            mov si, 16
            mov bp, 5
            mov al, 33
            call draw_rect

            ; redraw only the score digits
            mov si, str_score+6
            mov bx, 48
            mov dx, 12
            mov al, COL_GOLD
            mov ah, 1
            mov cl, 0
            call draw_text

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; decrease time bar automatically
time_tick:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            ; read BIOS timer
            mov ah, 0x00
            int 0x1A

            ; check if 18 ticks have passed
            mov ax, dx
            sub ax, [last_time_tick]
            cmp ax, 18
            jb time_done

            mov [last_time_tick], dx

            ; stop decreasing at zero
            cmp byte [time_remaining], 0
            je time_done

            ; calculate top row of remaining red bar
            xor ax, ax
            mov al, [time_remaining]

            mov dx, 141
            sub dx, ax

            ; erase one red row with black
            mov bx, 8
            mov si, 6
            mov bp, 1
            mov al, 0
            call draw_rect

            dec byte [time_remaining]

time_done:
            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; update fuel bar display
draw_fuel_level:
            push ax
            push bx
            push dx
            push si
            push bp

            ; clear old fuel
            mov bx, 176
            mov dx, 181
            mov si, 56
            mov bp, 7
            mov al, 0
            call draw_rect

            ; check remaining fuel
            mov al, [fuel_remaining]
            xor ah, ah
            mov si, ax

            cmp si, 0
            je fuel_draw_done

            ; draw remaining fuel
            mov bx, 176
            mov dx, 181
            mov bp, 7
            mov al, COL_FUEL

            ; change to red when fuel is low
            cmp byte [fuel_remaining], 7
            ja fuel_draw

            mov al, COL_TIMERED

fuel_draw:
            call draw_rect

fuel_draw_done:
            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret


; decrease fuel only while driving
fuel_tick:
            push ax
            push cx
            push dx

            ; read BIOS timer
            mov ah, 0x00
            int 0x1A

            ; do not consume fuel when stopped
            cmp byte [speed], 0
            je fuel_stopped

            ; check if 36 ticks have passed
            mov ax, dx
            sub ax, [last_fuel_tick]
            cmp ax, 36
            jb fuel_done

            mov [last_fuel_tick], dx

            ; do not go below zero
            cmp byte [fuel_remaining], 0
            je fuel_done

            dec byte [fuel_remaining]
            call draw_fuel_level
            jmp fuel_done

fuel_stopped:
            ; reset timer while stopped
            mov [last_fuel_tick], dx

fuel_done:
            pop dx
            pop cx
            pop ax
            ret

; distance grows with speed, score grows with distance
distance_tick:
            push ax
            push bx
            push cx
            push dx

            mov ah, 0x00
            int 0x1A                        ; dx = timer ticks

            cmp byte [speed], 0             ; stopped: no progress
            je dist_idle
            cmp byte [reversing], 0         ; reversing: no progress
            jne dist_idle

            mov ax, dx
            sub ax, [last_dist_tick]
            cmp ax, 3                       ; run every 3 ticks
            jb dist_done
            mov [last_dist_tick], dx

            xor ax, ax
            mov al, [speed]
            add [dist_acc], ax              ; faster = more progress

            xor bl, bl                      ; bl = distance changed?
dist_loop:  cmp word [dist_acc], DIST_DIV
            jb dist_show
            cmp word [distance], 1000       ; stop at the goal
            jae dist_cap
            sub word [dist_acc], DIST_DIV
            inc word [distance]
            add word [score], SCORE_PER_M
            mov bl, 1
            jmp dist_loop

dist_cap:   mov word [dist_acc], 0
dist_show:  cmp bl, 0
            je dist_done
            call update_dist_text
            call draw_dist
            call update_score_text
            call draw_score
            jmp dist_done

dist_idle:  mov [last_dist_tick], dx        ; no time builds up while stopped

dist_done:  pop dx
            pop cx
            pop bx
            pop ax
            ret


; convert [distance] into the 4 digits of str_dist
update_dist_text:
            push ax
            push bx
            push dx
            push si

            mov ax, [distance]
            mov bx, 10
            mov si, 8                       ; last digit position

dt_digit:   xor dx, dx
            div bx
            add dl, '0'
            mov [str_dist+si], dl
            dec si
            cmp si, 4
            ja dt_digit

            pop si
            pop dx
            pop bx
            pop ax
            ret


; erase and redraw only the distance text
draw_dist:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            mov bx, 24
            mov dx, 5
            mov si, 76
            mov bp, 5
            mov al, 33
            call draw_rect

            mov si, str_dist
            mov bx, 24
            mov dx, 5
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret
			
; clear any pending key presses
flush_keys:
            push ax
fk_loop:    mov ah, 0x01
            int 0x16
            jz fk_done
            mov ah, 0x00
            int 0x16
            jmp fk_loop
fk_done:    pop ax
            ret


; put every highway variable back to its starting value and redraw
reset_game:
            push ax
            push dx

            mov byte [speed], 0
            mov byte [lane], 2
            mov byte [reversing], 0
            mov word [score], 0
            mov word [distance], 0
            mov word [dist_acc], 0
            mov byte [time_remaining], 67
            mov byte [fuel_remaining], 28
            mov word [car1_y], 96
            mov word [car2_y], 91
            mov byte [car1_hit], 0
            mov byte [car2_hit], 0
            mov byte [car_drawing], 0
            mov byte [car_buffer_mode], 0
			mov byte [str_gear], 'D'

            call update_speed_text          ; refresh the number strings
            call update_dist_text
            call update_score_text
            call draw_scene                 ; full bars, fresh road and cars

            call flush_keys

            mov ah, 0x00                    ; restart all timers from now
            int 0x1A
            mov [last_time_tick], dx
            mov [last_fuel_tick], dx
            mov [last_dist_tick], dx
            mov [last_tick], dx

            pop dx
            pop ax
            ret
	; reset all important variables for a fresh Parking run

reset_parking:
            push ax
            push dx

            mov byte [speed], 0
            mov byte [lane], 2
            mov byte [reversing], 0

            mov word [score], 0
            mov word [distance], 0
            mov word [dist_acc], 0

            mov byte [time_remaining], 67
            mov byte [fuel_remaining], 28

            mov word [car1_y], 96
            mov word [car2_y], 91
            mov byte [car1_hit], 0
            mov byte [car2_hit], 0

            mov byte [parking_hit], 0
            mov word [parking_x], 154
            mov word [parking_y], 140

            mov word [sensor_dist], 0
            mov byte [sensor_level_shown], 255
            mov byte [parking_camera_mode], 0
            mov byte [parking_buffer_mode], 0

            mov byte [car_drawing], 0
            mov byte [car_buffer_mode], 0
            mov byte [str_gear], 'D'

            call update_speed_text
            call update_dist_text
            call update_score_text

            call flush_keys

            mov ah, 0x00
            int 0x1A
            mov [last_parking_tick], dx
            mov [last_time_tick], dx
            mov [last_fuel_tick], dx
            mov [last_dist_tick], dx
            mov [last_tick], dx

            pop dx
            pop ax
            ret		


; shared end screen input
; M = menu, R = retry, ESC = exit

end_wait:
            mov si, str_end_options
            mov bx, 111
            mov dx, 108
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text

end_key:
            mov ah, 0x00
            int 0x16

            cmp al, 27
            je exit_game

            cmp al, 'm'
            je menu_return
            cmp al, 'M'
            je menu_return

            cmp al, 'r'
            je restart_game
            cmp al, 'R'
            je restart_game

            jmp end_key

menu_return:
            jmp menu_start

restart_game:
            cmp byte [game_mode], 2
            je start_parking

            call reset_game
            jmp main_loop

; start menu screen
draw_menu:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            push es

            mov byte [car_drawing], 0
            mov byte [car_buffer_mode], 0
            mov byte [parking_camera_mode], 0

            mov ax, 0xA000              ; black background
            mov es, ax
            xor di, di
            xor al, al
            mov cx, 64000
            cld
            rep stosb

            mov si, str_title           ; gold title
            mov bx, 71
            mov dx, 40
            mov al, COL_GOLD
            mov ah, 3
            mov cl, 0
            call draw_text

            mov bx, 71                  ; orange line under title
            mov dx, 64
            mov si, 177
            mov bp, 2
            mov al, COL_ORANGE
            call draw_rect

            mov si, str_menu1           ; 1 HIGHWAY
            mov bx, 125
            mov dx, 90
            mov al, 15
            mov ah, 2
            mov cl, 0
            call draw_text

            mov si, str_menu2           ; 2 PARKING
            mov bx, 125
            mov dx, 115
            call draw_text

            mov si, str_menu_esc        ; ESC EXIT
            mov bx, 144
            mov dx, 160
            mov al, 7
            mov ah, 1
            call draw_text

            pop es
            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret


; one traffic cone: BX = centre x, DX = top y
draw_cone:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp
            push di

            mov di, bx                  ; di = centre x
            xor cx, cx                  ; cx = row 0..9

cone_row:   mov si, cx
            add si, 3                   ; width grows by 1 per row
            mov bx, si
            shr bx, 1
            neg bx
            add bx, di                  ; left edge = centre - width/2

            mov al, COL_ORANGE
            cmp cx, 6
            jb cone_draw
            cmp cx, 9
            jae cone_draw
            mov al, 15                  ; white stripe on rows 4 and 5
cone_draw:  mov bp, 1
            call draw_rect

            inc dx
            inc cx
            cmp cx, 17
            jne cone_row

            mov bx, di                  ; black base
            sub bx, 10
            mov si, 20
            mov bp, 3
            mov al, 0
            call draw_rect

            pop di
            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret


; banner at the top: PARKING - LEVEL 2
draw_banner:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            ; Compact dark top banner, as in Figure 2.
            mov bx, 109
            mov dx, 3
            mov si, 103
            mov bp, 15
            mov al, 0
            call draw_rect

            mov si, str_banner
            mov bx, 126
            mov dx, 8
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret


; parking score at top left of the blue sky
parking_draw_score:
            push ax
            push bx
            push cx
            push dx
            push si

            mov si, str_score
            mov bx, 24
            mov dx, 7
            mov al, COL_GOLD
            mov ah, 1
            mov cl, 0
            call draw_text

            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; full parking screen: lot, bay, parked cars, banner, two cones
draw_parking_scene:
            push ax
            push bx
            push dx

            mov byte [car_drawing], 0
            mov byte [car_buffer_mode], 0

            call draw_parking_lot

            ; Cones share the camera movement with the other obstacles.
            mov byte [parking_camera_mode], 1
            mov bx, 108                 ; left cone
            mov dx, 102
            call draw_cone
            mov bx, 211                 ; right cone
            mov dx, 102
            call draw_cone
            mov byte [parking_camera_mode], 0

            call draw_banner
            call parking_draw_score
            call draw_timebar
            call draw_speedbox
            call draw_fuelbar
            call draw_parking_wheel
            call parking_draw_gear
            call parking_sensor_init
            call parking_draw_guide

            cmp byte [parking_hit], 0
            je parking_scene_ok
            mov si, str_parking_hit
            mov bx, 145
            mov dx, 154
            mov al, 12
            mov ah, 2
            mov cl, 0
            call draw_text
parking_scene_ok:
            pop dx
            pop bx
            pop ax
            ret


; Legacy top-down car helper (not called in the first-person scene).
parking_draw_player:
            push ax
            push bx
            push dx
            push si
            push bp

            mov bx, [parking_x]
            mov dx, [parking_y]
            mov si, 12
            mov bp, 16
            mov al, COL_GOLD
            cmp byte [parking_hit], 0
            je parking_body
            mov al, 12                ; red after hitting an obstacle
parking_body:
            call draw_rect

            mov bx, [parking_x]      ; dark rear window
            add bx, 2
            mov dx, [parking_y]
            add dx, 3
            mov si, 8
            mov bp, 5
            mov al, 58
            call draw_rect

            mov bx, [parking_x]      ; rear lights
            add bx, 1
            mov dx, [parking_y]
            add dx, 12
            mov si, 2
            mov bp, 2
            mov al, 12
            call draw_rect
            mov bx, [parking_x]
            add bx, 9
            call draw_rect

            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret

; save what is behind the player car to remove it cleanly
parking_save_under:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            push ds
            push es

            mov ax, [parking_y]
            mov bx, 320
            mul bx
            add ax, [parking_x]
            mov si, ax
            mov di, parking_under
            mov ax, 0xA000
            mov ds, ax
            push cs
            pop es
            mov bp, 16
            cld
park_save_row:
            mov cx, 12
            rep movsb
            add si, 308
            dec bp
            jnz park_save_row

            pop es
            pop ds
            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; restore the exact background without redrawing Zara's parking scene
parking_restore_under:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            push ds
            push es

            mov ax, [parking_y]
            mov bx, 320
            mul bx
            add ax, [parking_x]
            mov di, ax
            mov si, parking_under
            push cs
            pop ds
            mov ax, 0xA000
            mov es, ax
            mov bp, 16
            cld
park_restore_row:
            mov cx, 12
            rep movsb
            add di, 308
            dec bp
            jnz park_restore_row

            pop es
            pop ds
            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; show D or R on the parking dashboard
parking_draw_gear:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            mov bx, 239
            mov dx, 180
            mov si, 18
            mov bp, 14
            mov al, COL_DASH
            call draw_rect

            mov si, str_gear
            mov bx, 244
            mov dx, 182
            mov al, 15
            mov ah, 2
            mov cl, 0
            call draw_text

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; BX = obstacle left, DX = top, SI = width, BP = height
; if player's 12 x 16 rectangle overlaps it, remember the collision
parking_test_rect:
            push ax

            mov ax, [parking_x]
            add ax, 12
            cmp ax, bx
            jbe park_rect_done
            mov ax, bx
            add ax, si
            cmp word [parking_x], ax
            jae park_rect_done

            mov ax, [parking_y]
            add ax, 16
            cmp ax, dx
            jbe park_rect_done
            mov ax, dx
            add ax, bp
            cmp word [parking_y], ax
            jae park_rect_done

            mov byte [parking_hit], 1
            mov byte [speed], 0
park_rect_done:
            pop ax
            ret

; check all three parked cars and both parking cones
parking_check_contact:
            push bx
            push dx
            push si
            push bp

            mov bx, 68               ; white parked car
            mov dx, 82
            mov si, 42
            mov bp, 33
            call parking_test_rect

            mov bx, 214              ; large red parked car
            mov dx, 81
            mov si, 48
            mov bp, 33
            call parking_test_rect

            mov bx, 116              ; small red parked car
            mov dx, 87
            mov si, 22
            mov bp, 18
            call parking_test_rect

            mov bx, 98               ; left cone, including black base
            mov dx, 102
            mov si, 20
            mov bp, 20
            call parking_test_rect

            mov bx, 201              ; right cone
            call parking_test_rect

            pop bp
            pop si
            pop dx
            pop bx
            ret

; After a move, keep the dashboard and bonnet on screen.
; Redraw only the moving part of the parking view, avoiding flicker.
parking_finish_move:
            call parking_check_contact
            call update_speed_text
            call parking_redraw_motion
            call draw_speed_digits
            call parking_draw_guide
            ret

; Refresh scenery ONLY above the fixed bonnet (rows 66..142).
; This is much faster than clearing and redrawing the entire screen.
parking_redraw_motion:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push ds
            push es

            mov byte [parking_camera_mode], 0
            mov byte [parking_buffer_mode], 1

            ; Prepare the moving scenery in RAM, not directly on screen.
            ; 77 rows (66..142) need 24640 bytes in the scratch buffers.
            push cs
            pop es
            mov di, traffic_frame
            mov al, 34
            mov cx, 6720            ; grass: 21 rows
            cld
            rep stosb
            mov al, 62
            mov cx, 17920           ; asphalt: 56 rows
            rep stosb

            mov byte [parking_camera_mode], 1
            call draw_parking_bay
            call draw_parked_cars
            mov bx, 108
            mov dx, 102
            call draw_cone
            mov bx, 211
            mov dx, 102
            call draw_cone
            mov byte [parking_camera_mode], 0
            mov byte [parking_buffer_mode], 0

            ; Copy only the region that can move.
            ; Keep the time bar at x=8..13 and parking wheel on screen.
            push cs
            pop ds
            mov si, traffic_frame
            mov ax, 0xA000
            mov es, ax
            mov di, 21120           ; start of screen row 66
            cld

            ; Rows 66..125: copy columns 32..319 (288 bytes).
            mov bx, 60
park_copy_upper:
            add si, 32
            add di, 32
            mov cx, 144            ; 144 words = 288 bytes
            rep movsw
            ; SI and DI are now at the start of the next row.
            dec bx
            jnz park_copy_upper

            ; Rows 126..142: copy columns 32..247 (216 bytes).
            ; Do not overwrite the left edge of the parking wheel.
            mov bx, 17
park_copy_lower:
            add si, 32
            add di, 32
            mov cx, 108            ; 108 words = 216 bytes
            rep movsw
            add si, 72             ; 320 - (32 + 216) = 72
            add di, 72
            dec bx
            jnz park_copy_lower

            ; The sensor overlaps rows 136..142, so refresh it only.
            ; Do not redraw the fixed time bar or steering wheel.
            call parking_update_sensor

            pop es
            pop ds
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; move forward or backward every 3 BIOS ticks while speed is nonzero
parking_tick:
            push ax
            push bx
            push dx

            cmp byte [speed], 0
            jne park_tick_running
            jmp park_tick_end

park_tick_running:
            mov ah, 0x00
            int 0x1A
            mov ax, dx
            sub ax, [last_parking_tick]
            cmp ax, 3
            jae park_tick_ready
            jmp park_tick_end
park_tick_ready:
            mov [last_parking_tick], dx

            mov bx, 1               ; speed 5..10: 1 pixel per update
            cmp byte [speed], 15
            jb park_tick_step
            mov bx, 2               ; speed 15..20: 2 pixels
            cmp byte [speed], 25
            jb park_tick_step
            mov bx, 3               ; speed 25..30: 3 pixels

park_tick_step:
            mov ax, [parking_y]
            cmp byte [reversing], 0
            jne park_tick_reverse

            sub ax, bx              ; forward goes toward the P bay
            cmp ax, 35
            jae park_tick_y_ok
            mov ax, 35
            jmp park_tick_stop

park_tick_reverse:
            add ax, bx              ; reverse moves away from P bay
            cmp ax, 150
            jbe park_tick_y_ok
            mov ax, 150

park_tick_stop:
            mov byte [speed], 0

park_tick_y_ok:
            mov [parking_y], ax
            call parking_finish_move

park_tick_end:
            pop dx
            pop bx
            pop ax
            ret
			
; BX = obstacle left, DX = top, SI = width, BP = height
; keeps the smallest gap between player and obstacle in [sensor_dist]
parking_sensor_rect:
            push ax
            push cx
            push di

            xor cx, cx                  ; cx = horizontal gap
            mov ax, bx
            sub ax, [parking_x]
            sub ax, 12                  ; obstacle left minus player right
            jle psr_x2
            mov cx, ax
            jmp psr_y
psr_x2:     mov ax, [parking_x]
            sub ax, bx
            sub ax, si                  ; player left minus obstacle right
            jle psr_y
            mov cx, ax

psr_y:      xor di, di                  ; di = vertical gap
            mov ax, dx
            sub ax, [parking_y]
            sub ax, 16                  ; obstacle top minus player bottom
            jle psr_y2
            mov di, ax
            jmp psr_max
psr_y2:     mov ax, [parking_y]
            sub ax, dx
            sub ax, bp                  ; player top minus obstacle bottom
            jle psr_max
            mov di, ax

psr_max:    cmp cx, di                  ; distance = larger of the two gaps
            jae psr_cmp
            mov cx, di
psr_cmp:    cmp cx, [sensor_dist]
            jae psr_done
            mov [sensor_dist], cx
psr_done:   pop di
            pop cx
            pop ax
            ret


; find the nearest obstacle and update the bar if the level changed
parking_update_sensor:
            push ax
            push bx
            push dx
            push si
            push bp

            mov word [sensor_dist], 9999

            mov bx, 68                  ; white parked car
            mov dx, 82
            mov si, 42
            mov bp, 33
            call parking_sensor_rect

            mov bx, 214                 ; large red parked car
            mov dx, 81
            mov si, 48
            mov bp, 33
            call parking_sensor_rect

            mov bx, 116                 ; small red parked car
            mov dx, 87
            mov si, 22
            mov bp, 18
            call parking_sensor_rect

            mov bx, 98                  ; left cone
            mov dx, 102
            mov si, 20
            mov bp, 20
            call parking_sensor_rect

            mov bx, 201                 ; right cone
            call parking_sensor_rect

            mov al, 0                   ; green: far
            cmp word [sensor_dist], SENSOR_YELLOW
            ja sensor_level_set
            mov al, 1                   ; yellow: nearer
            cmp word [sensor_dist], SENSOR_RED
            ja sensor_level_set
            mov al, 2                   ; red: closest

sensor_level_set:
            mov [sensor_level_shown], al
            ; Refresh the distance text and lamps after scenery redraw,
            ; even when the green/yellow/red band stays the same.
            call parking_draw_sensor

sensor_update_done:
            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret


; fill the bar for the current level: 1/3 green, 2/3 yellow, full red
parking_draw_sensor:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            ; Show an approximate distance, updated on each movement.
            ; 100 world pixels = 1.0 m in this simple HUD scale.
            mov ax, [sensor_dist]
            cmp ax, 994
            jbe sensor_distance_ok
            mov ax, 994
sensor_distance_ok:
            add ax, 5                   ; round to one decimal
            mov bl, 100
            div bl
            add al, '0'
            mov [str_sensor_readout+7], al

            mov al, ah
            xor ah, ah
            mov bl, 10
            div bl
            add al, '0'
            mov [str_sensor_readout+9], al

            ; Centered sensor label below the visible parking bay.
            mov bx, 131
            mov dx, 136
            mov si, 62
            mov bp, 7
            mov al, 62
            call draw_rect

            mov si, str_sensor_readout
            mov bx, 135
            mov dx, 137
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text

            ; Eight segmented indicator lamps:
            ; green=3 illuminated, yellow=5, red=8.
            mov cx, 8
            mov bx, 122
sensor_block_loop:
            mov dx, 145
            mov si, 8
            mov bp, 5
            mov al, 0                   ; dark/empty lamp

            cmp cx, 6                   ; first three lamps
            jae sensor_green_slot
            cmp cx, 4                   ; next two lamps
            jae sensor_yellow_slot
            jmp sensor_red_slot

sensor_green_slot:
            mov al, COL_FUEL
            jmp sensor_block_draw

sensor_yellow_slot:
            cmp byte [sensor_level_shown], 0
            je sensor_block_draw
            mov al, 14
            jmp sensor_block_draw

sensor_red_slot:
            cmp byte [sensor_level_shown], 2
            jne sensor_block_draw
            mov al, 12

sensor_block_draw:
            call draw_rect
            add bx, 10
            loop sensor_block_loop

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

parking_sensor_init:
            mov byte [sensor_level_shown], 255
            call parking_update_sensor
            ret


; True if the hidden player collision box is entirely inside the P bay.
; AL = 1 inside, AL = 0 outside. Works even while the car moves.
parking_position_ready:
            push bx
            push dx
            mov al, 0
            mov bx, [parking_y]
            cmp bx, 101
            jb park_position_done
            cmp bx, 110
            ja park_position_done
            sub bx, 101
            mov dx, bx
            shr dx, 1
            shr dx, 1
            sub bx, dx
            mov dx, 143
            sub dx, bx
            inc dx
            cmp word [parking_x], dx
            jb park_position_done
            mov dx, 177
            add dx, bx
            sub dx, 12
            cmp word [parking_x], dx
            ja park_position_done
            mov al, 1
park_position_done:
            pop dx
            pop bx
            ret

; A clear cue on the bonnet: DRIVE TO P or BRAKE NOW.
; The actual success rule is unchanged: speed zero, inside, no collision.
parking_draw_guide:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            mov bx, 119
            mov dx, 152
            mov si, 84
            mov bp, 14
            mov al, 0
            call draw_rect

            cmp byte [parking_hit], 0
            jne park_guide_hit
            call parking_position_ready
            cmp al, 1
            jne park_guide_drive

            mov si, str_park_brake
            mov bx, 125
            mov dx, 154
            mov al, 14
            mov ah, 2
            mov cl, 0
            call draw_text
            jmp park_guide_done

park_guide_drive:
            mov si, str_park_drive
            mov bx, 141
            mov dx, 156
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text
            jmp park_guide_done

park_guide_hit:
            mov si, str_parking_hit
            mov bx, 149
            mov dx, 154
            mov al, 12
            mov ah, 2
            mov cl, 0
            call draw_text

park_guide_done:
            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; HAREEM DAY 10 - success only when completely inside the P bay
; player car is 12 pixels wide and 16 pixels tall
; visible bay: x143..177 at y101, widening to x125..195 by y125
; returns AL = 1 for success, or AL = 0 otherwise
parking_check_success:
            mov al, 0
            cmp byte [speed], 0
            jne park_not_ready
            cmp byte [parking_hit], 0
            jne park_not_ready
            call parking_position_ready
park_not_ready:
            ret

parking_success:
            mov bx, 92                 ; grey frame
            mov dx, 60
            mov si, 136
            mov bp, 59
            mov al, 7
            call draw_rect

            mov bx, 94                 ; black centre
            mov dx, 62
            mov si, 132
            mov bp, 55
            mov al, 0
            call draw_rect

            mov si, str_parking_success
            mov bx, 100
            mov dx, 77
            mov al, COL_GOLD
            mov ah, 2
            mov cl, 0
            call draw_text

            mov si, str_menu_esc
            mov bx, 144
            mov dx, 92
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text

            mov si, str_end_options
            mov bx, 111
            mov dx, 104
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text

            call flush_keys

park_success_key:
            mov ah, 0x00
            int 0x16

            cmp al, 27
            je exit_game

            cmp al, 'm'
            je menu_start
            cmp al, 'M'
            je menu_start

            cmp al, 'r'
            je start_parking
            cmp al, 'R'
            je start_parking

            jmp park_success_key

; menu: wait for 1, 2 or Esc (digits work only here)
menu_start:
            call draw_menu
            call flush_keys

menu_key:   mov ah, 0x00
            int 0x16

            cmp al, '1'
            je start_highway
            cmp al, '2'
            je start_parking
            cmp al, 27
            je exit_game
            jmp menu_key

start_highway:
            mov byte [game_mode], 1
            call reset_game
            jmp main_loop

start_parking:
            mov byte [game_mode], 2

            call reset_parking

            call draw_parking_scene
            call flush_keys

            mov ah, 0x00
            int 0x1A
            mov [last_parking_tick], dx

            jmp parking_loop

; HAREEM DAY 9 - parking-only controls (Highway loop is unchanged)
parking_loop:
            call parking_tick
            call parking_check_success
            cmp al, 1
            jne parking_input
            jmp parking_success
parking_input:
            mov ah, 0x01
            int 0x16
            jz parking_loop

            mov ah, 0x00
            int 0x16
            cmp al, 27
            je exit_game
            cmp al, ' '
            je parking_brake
            cmp ah, 0x48
            je parking_accel
            cmp ah, 0x50
            je parking_reverse
            cmp ah, 0x4B
            je parking_left
            cmp ah, 0x4D
            je parking_right
            jmp parking_loop

parking_accel:
            cmp byte [speed], 30
            jae park_accel_end
            add byte [speed], 5
            call update_speed_text
            call draw_speed_digits
park_accel_end:
            jmp parking_loop

parking_brake:
            cmp byte [speed], 0
            je park_brake_end
            sub byte [speed], 5
            cmp byte [speed], 0
            jne parking_brake_draw
            mov byte [reversing], 0    ; same rule as Highway
            mov byte [str_gear], 'D'
            call parking_draw_gear
parking_brake_draw:
            call update_speed_text
            call draw_speed_digits
park_brake_end:
            jmp parking_loop

parking_reverse:
            cmp byte [speed], 0      ; Down works only when stopped
            jne park_reverse_end
            mov byte [reversing], 1
            mov byte [str_gear], 'R'
            call parking_draw_gear
park_reverse_end:
            jmp parking_loop

parking_left:
            cmp word [parking_x], 24
            jbe park_left_end
            sub word [parking_x], 4
            call parking_finish_move
park_left_end:
            jmp parking_loop

parking_right:
            cmp word [parking_x], 284
            jae park_right_end
            add word [parking_x], 4
            call parking_finish_move
park_right_end:
            jmp parking_loop
			
; advance the scenery; faster car = bigger step
scroll_step:
            push ax
            push bx

            xor ax, ax
            mov al, [speed]
            mov bl, 5
            div bl
            xor ah, ah
            add ax, 12                  ; step = 12 + speed/5
            mov bx, ax

            add [scroll_dash], bx
            cmp word [scroll_dash], DASH_P
            jb ss_tree
            sub word [scroll_dash], DASH_P
ss_tree:    add [scroll_tree], bx
            cmp word [scroll_tree], TREE_P
            jb ss_done
            sub word [scroll_tree], TREE_P
ss_done:    pop bx
            pop ax
            ret


; DX = row: draw the two white lane lines for that row (into the buffer)
draw_lane_pair:
            push ax
            push bx
            push cx
            push si
            push di

            mov ax, dx
            sub ax, 86
            shl ax, 1
            shl ax, 1                   ; (row - 86) * 4
            mov bx, 9
            push dx
            xor dx, dx
            div bx                      ; ax = widening
            pop dx

            mov si, 156
            sub si, ax                  ; left line x
            mov di, 163
            add di, ax                  ; right line x

            mov al, 15
            mov cx, si
            call draw_pixel
            mov cx, di
            call draw_pixel

            cmp dx, 108                 ; nearer dashes are wider
            jb lp_done
            mov cx, si
            dec cx
            call draw_pixel
            mov cx, di
            inc cx
            call draw_pixel

            cmp dx, 126
            jb lp_done
            mov cx, si
            sub cx, 2
            call draw_pixel
            mov cx, di
            add cx, 2
            call draw_pixel

lp_done:    pop di
            pop si
            pop cx
            pop bx
            pop ax
            ret


; four scrolling lane dashes
draw_dashes:
            push ax
            push bx
            push dx
            push si
            push di

            xor si, si                  ; dash number 0..3
dd_next:    mov ax, si
            mov bx, DASH_GAP
            mul bx
            add ax, DASH_P
            sub ax, [scroll_dash]
            cmp ax, DASH_P
            jb dd_have
            sub ax, DASH_P
dd_have:    mov di, ax                  ; di = near end distance
            mov bx, ax
            add bx, DASH_LEN            ; bx = far end distance

            cmp di, 64
            jae dd_near_ok
            mov di, 64                  ; already under the bonnet
dd_near_ok: cmp bx, 666
            jbe dd_far_ok
            mov bx, 666                 ; horizon
dd_far_ok:  cmp bx, di
            jbe dd_skip                 ; nothing visible

            mov ax, 4000                ; row = 80 + 4000 / distance
            xor dx, dx
            div di
            add ax, 80
            mov di, ax                  ; di = near row

            mov ax, 4000
            xor dx, dx
            div bx
            add ax, 80
            mov dx, ax                  ; dx = far row (start)

dd_row:     call draw_lane_pair
            inc dx
            cmp dx, di
            jbe dd_row

dd_skip:    inc si
            cmp si, 4
            jb dd_next

            pop di
            pop si
            pop dx
            pop bx
            pop ax
            ret


; one tree: uses tree_row (ground row), tree_s (size), tree_cx (centre x)
draw_tree:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            mov ax, [tree_s]
            shr ax, 1
            inc ax
            mov bp, ax                  ; trunk height = s/2 + 1

            mov ax, [tree_s]
            xor dx, dx
            mov cx, 5
            div cx
            inc ax
            mov si, ax                  ; trunk width = 1 + s/5

            mov bx, si
            shr bx, 1
            neg bx
            add bx, [tree_cx]           ; trunk left x
            mov dx, [tree_row]
            sub dx, bp                  ; trunk top row
            mov al, 6                   ; brown
            call draw_rect

            mov si, [tree_s]            ; leaves: s x s square above the trunk
            mov bx, si
            shr bx, 1
            neg bx
            add bx, [tree_cx]
            mov dx, [tree_row]
            sub dx, bp
            sub dx, si
            mov bp, si
            mov al, 63                  ; dark green
            call draw_rect

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret


; six trees, three on each side, growing and moving outward as they pass
draw_roadside:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp

            xor si, si                  ; tree number 0..5 (even = left)
rs_next:    mov ax, si
            mov bx, TREE_GAP
            mul bx
            add ax, TREE_P
            sub ax, [scroll_tree]
            cmp ax, TREE_P
            jb rs_have
            sub ax, TREE_P
rs_have:    cmp ax, 64
            jb rs_skip                  ; already past us

            mov bx, ax
            mov ax, 4000
            xor dx, dx
            div bx
            add ax, 80
            mov di, ax                  ; di = ground row
            mov [tree_row], ax

            mov cx, di
            sub cx, 86                  ; cx = k (0 far .. 56 near)

            mov ax, cx
            xor dx, dx
            mov bx, 6
            div bx
            mov bp, ax                  ; bp = k / 6
            add ax, 2
            mov [tree_s], ax            ; size = 2 + k/6

            mov ax, cx
            xor dx, dx
            mov bx, 3
            div bx
            add ax, cx                  ; k + k/3 (road edge shift)
            add ax, bp
            mov bx, [tree_s]
            shr bx, 1
            add ax, bx
            add ax, 5                   ; ax = distance outside the road

            test si, 1
            jnz rs_right
            mov bx, 150
            sub bx, ax
            jmp rs_xset
rs_right:   mov bx, 170
            add bx, ax
rs_xset:    mov [tree_cx], bx

            mov ax, [tree_s]            ; keep clear of the wheel side
            shr ax, 1
            add ax, bx
            cmp ax, 254
            ja rs_skip

            call draw_tree

rs_skip:    inc si
            cmp si, 6
            jb rs_next

            pop bp
            pop di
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
            jmp menu_start


			
; main keyboard loop
main_loop:
            call time_tick
            call fuel_tick
            call distance_tick

            ; check win condition
            cmp word [distance], 1000
            jb check_time
            jmp win_game
check_time:
            ; check if time has finished
            cmp byte [time_remaining], 0
            jne check_fuel
            jmp time_over

check_fuel:
            ; check if fuel is empty
            cmp byte [fuel_remaining], 0
            jne game_continue
            jmp fuel_over

game_continue:
            call traffic_tick
            ; check if a key is available
            mov ah, 0x01
            int 0x16
            jz main_loop

            ; read the key
            mov ah, 0x00
            int 0x16

            cmp al, 27                  ; Esc exits
            je exit_game

            cmp al, ' '                 ; Space brakes
            je brake_car

            cmp ah, 0x48                ; Up
            je accel_car
            cmp ah, 0x4B                ; Left     ; ZARA
            je move_left
            cmp ah, 0x4D                ; Right    ; ZARA
            je move_right
            cmp ah, 0x50                ; Down     ; ZARA
            je move_down
            jmp main_loop

accel_car:
            cmp byte [speed], 120
            jae main_loop
            add byte [speed], 5
            call update_speed_text
            call draw_speed_digits
            jmp main_loop

brake_car:
            cmp byte [speed], 0
            je main_loop
            sub byte [speed], 5
            cmp byte [speed], 0         ; stopped: back to forward gear   ; ZARA
            jne brake_draw
            mov byte [reversing], 0
            call show_state
brake_draw:
            call update_speed_text
            call draw_speed_digits
            jmp main_loop

move_left:                              ; ZARA
            cmp byte [lane], 1          ; already in lane 1: ignore
            je main_loop
            dec byte [lane]
            call show_state
            jmp main_loop

move_right:                             ; ZARA
            cmp byte [lane], 3          ; already in lane 3: ignore
            je main_loop
            inc byte [lane]
            call show_state
            jmp main_loop

move_down:                              ; ZARA
            cmp byte [speed], 0         ; Down only works at speed 0
            jne main_loop               ; moving: ignore, never brakes
            mov byte [reversing], 1
            call show_state
            jmp main_loop


; show out of fuel screen
fuel_over:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            ; black message box
            mov bx, 94
            mov dx, 54
            mov si, 132
            mov bp, 62
            mov al, 0
            call draw_rect

            ; display OUT OF FUEL
            mov si, str_nofuel
            mov bx, 116
            mov dx, 68
            mov al, COL_TIMERED
            mov ah, 2
            mov cl, 0
            call draw_text

            ; display ESC
            mov si, str_exit
            mov bx, 148
            mov dx, 96
            mov al, 15
            mov ah, 2
            mov cl, 0
            call draw_text

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
			
            jmp end_wait


; show time up screen
time_over:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            ; black message box
            mov bx, 94
            mov dx, 54
            mov si, 132
            mov bp, 62
            mov al, 0
            call draw_rect

            ; display TIME UP
            mov si, str_timeup
            mov bx, 118
            mov dx, 66
            mov al, COL_TIMERED
            mov ah, 3
            mov cl, 0
            call draw_text

            ; display ESC
            mov si, str_exit
            mov bx, 148
            mov dx, 96
            mov al, 15
            mov ah, 2
            mov cl, 0
            call draw_text

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
		    jmp end_wait
			

time_wait:
            mov ah, 0x00
            int 0x16

            cmp al, 27
            jne time_wait

            jmp exit_game

; show win screen when distance reaches 1000
win_game:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp

            ; draw black message box
            mov bx, 94
            mov dx, 54
            mov si, 132
            mov bp, 62
            mov al, 0
            call draw_rect

            ; display YOU WIN
            mov si, str_win
            mov bx, 118
            mov dx, 66
            mov al, COL_GOLD
            mov ah, 3
            mov cl, 0
            call draw_text

            ; display ESC
            mov si, str_exit
            mov bx, 148
            mov dx, 96
            mov al, 15
            mov ah, 2
            mov cl, 0
            call draw_text

            pop bp
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
			
            jmp end_wait

            ; stop gameplay and wait for ESC
win_wait:
            mov ah, 0x00
            int 0x16

            cmp al, 27
            jne win_wait

            jmp exit_game

exit_game:
            ; restore text mode
            mov ax, 0x0003
            int 0x10

            ; exit program
            mov ax, 0x4c00
            int 0x21


; Horizontal half-widths of wheel for rows y126..198.
park_wheel_outer:
            db 0, 8, 11, 14, 16, 18, 19, 21, 22, 23, 24, 25
            db 26, 27, 28, 29, 29, 30, 31, 31, 32, 32, 33, 33
            db 33, 34, 34, 34, 35, 35, 35, 35, 35, 35, 35, 35
            db 36, 35, 35, 35, 35, 35, 35, 35, 35, 34, 34, 34
            db 33, 33, 33, 32, 32, 31, 31, 30, 29, 29, 28, 27
            db 26, 25, 24, 23, 22, 21, 19, 18, 16, 14, 11, 8
            db 0
park_wheel_inner:
            db 255, 255, 255, 255, 255, 255, 255, 255, 255, 0, 7, 10
            db 12, 14, 15, 16, 18, 19, 20, 20, 21, 22, 23, 23
            db 24, 24, 25, 25, 25, 26, 26, 26, 26, 26, 26, 26
            db 27, 26, 26, 26, 26, 26, 26, 26, 25, 25, 25, 24
            db 24, 23, 23, 22, 21, 20, 20, 19, 18, 16, 15, 14
            db 12, 10, 7, 0, 255, 255, 255, 255, 255, 255, 255, 255
            db 255
park_wheel_hub:
            db 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255
            db 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255
            db 255, 255, 0, 4, 6, 7, 8, 8, 9, 9, 9, 9
            db 10, 9, 9, 9, 9, 8, 8, 7, 6, 4, 0, 255
            db 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255
            db 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255
            db 255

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
			db 61, 62, 50, 10
            db 62, 30, 30, 32    ; parking lot soft grey
            db 63, 13, 31, 23    ; dark green parking bay and horizon

str_speed:  db '000', 0
speed:      db 0
lane:       db 2              ; current lane: 1, 2 or 3
reversing:  db 0              ; 0 = forward (D), 1 = reverse (R)
; traffic car positions
car1_lane:  db 1
car1_y:     dw 96

car2_lane:  db 3
car2_y:     dw 91
score:      dw 0                ; was 4793
distance:   dw 0
dist_acc:   dw 0
last_dist_tick: dw 0
car1_hit:   db 0
car2_hit:   db 0
traffic_refresh: db 0
last_tick: dw 0

; time bar variables
time_remaining: db 67
last_time_tick: dw 0

; fuel variables
fuel_remaining: db 28
last_fuel_tick: dw 0

car_drawing: db 0
car_shift:   dw 0
; traffic perspective variables
car_source_x:  dw 0
car_source_y:  dw 0
car_target_x:  dw 0
car_target_y:  dw 0
car_scale:     db 3
car_direction: db 0
str_lane:   db 'L2', 0
str_gear:   db 'D', 0
str_kmh:    db 'km/h', 0
str_fuel:   db 'FUEL', 0
str_e:      db 'E', 0
str_f:      db 'F', 0
str_time:   db 'Time', 0
str_dist:   db 'DIST 0000 / 1000 m', 0
str_score:  db 'SCORE 0000', 0
str_win:   db 'YOU WIN', 0
str_parking_p: db 'P', 0
str_parking_success: db 'PARKING SUCCESS', 0
str_park_brake: db 'BRAKE NOW', 0
str_park_drive: db 'DRIVE TO P', 0

; HAREEM DAY 9 parking movement and collision state
parking_x: dw 154
parking_y: dw 140
parking_hit: db 0           ; stays 1 after touching an obstacle
last_parking_tick: dw 0
parking_under: times 192 db 0  ; 12 x 16 background under player car
sensor_dist:        dw 0
sensor_level_shown: db 255      ; 0 green, 1 yellow, 2 red, 255 = not drawn yet
parking_camera_mode: db 0     ; 1 while drawing moving parking scenery
parking_buffer_mode: db 0     ; 1 during off-screen Parking rendering
str_sensor_readout: db 'SENSOR 0.0 m', 0
str_parking_hit:    db 'HIT', 0
str_sensor:         db 'SENSOR', 0
game_mode:     db 0                 ; 1 = highway, 2 = parking
str_title:     db 'DR DRIVING LITE', 0
str_menu1:     db '1 HIGHWAY', 0
str_menu2:     db '2 PARKING', 0
str_menu_esc:  db 'ESC EXIT', 0
str_banner:    db 'PARKING - LEVEL 2', 0
str_exit:  db 'ESC', 0
str_retry:  db 'R RETRY', 0
str_end_options: db 'M MENU R RETRY', 0
str_timeup: db 'TIME UP', 0
str_nofuel: db 'OUT OF FUEL', 0


; variables used by draw_text / draw_glyph
tx_x:       dw 0
tx_y:       dw 0
tx_col:     db 0
tx_scale:   db 1
tx_ex:      db 0
tx_r:       db 0

; tiny 3x5 font: letter, then 5 rows (bit 2 = left pixel, bit 0 = right)
font_table:
            db '0', 0b111,0b101,0b101,0b101,0b111
            db '1', 0b010,0b110,0b010,0b010,0b111
            db '2', 0b111,0b001,0b111,0b100,0b111
            db '3', 0b111,0b001,0b111,0b001,0b111
            db '4', 0b101,0b101,0b111,0b001,0b001
            db '5', 0b111,0b100,0b111,0b001,0b111
            db '6', 0b111,0b100,0b111,0b101,0b111
            db '7', 0b111,0b001,0b001,0b010,0b010
            db '8', 0b111,0b101,0b111,0b101,0b111
            db '9', 0b111,0b101,0b111,0b001,0b111
            db 'B', 0b110,0b101,0b110,0b101,0b110
            db 'C', 0b111,0b100,0b100,0b100,0b111
            db 'D', 0b110,0b101,0b101,0b101,0b110
            db 'E', 0b111,0b100,0b111,0b100,0b111
            db 'F', 0b111,0b100,0b111,0b100,0b100
            db 'I', 0b111,0b010,0b010,0b010,0b111
            db 'L', 0b100,0b100,0b100,0b100,0b111
            db 'O', 0b111,0b101,0b101,0b101,0b111
            db 'R', 0b110,0b101,0b110,0b101,0b101
            db 'S', 0b111,0b100,0b111,0b001,0b111
            db 'T', 0b111,0b010,0b010,0b010,0b010
            db 'U', 0b101,0b101,0b101,0b101,0b111
            db 'e', 0b011,0b101,0b111,0b100,0b011
            db 'h', 0b100,0b100,0b110,0b101,0b101
            db 'i', 0b010,0b000,0b010,0b010,0b010
            db 'k', 0b100,0b101,0b110,0b101,0b101
            db 'm', 0b000,0b111,0b111,0b101,0b101
            db '/', 0b001,0b001,0b010,0b100,0b100
            db 'Y', 0b101,0b101,0b010,0b010,0b010
            db 'W', 0b101,0b101,0b111,0b111,0b101
            db 'N', 0b101,0b111,0b111,0b111,0b101
            db 'M', 0b101,0b111,0b111,0b101,0b101
            db 'P', 0b110,0b101,0b110,0b100,0b100
            db 'H', 0b101,0b101,0b111,0b101,0b101
            db 'G', 0b111,0b100,0b101,0b101,0b111
            db 'A', 0b111,0b101,0b111,0b101,0b101
            db 'K', 0b101,0b101,0b110,0b101,0b101
            db 'V', 0b101,0b101,0b101,0b101,0b010
            db 'X', 0b101,0b101,0b010,0b101,0b101
            db '-', 0b000,0b000,0b111,0b000,0b000
            db '.', 0b000,0b000,0b000,0b000,0b010
            db 0         ; end of table
			; prepare traffic off-screen
car_buffer_mode: db 0
scroll_dash: dw 0
scroll_tree: dw 0
tree_row:    dw 0
tree_s:      dw 0
tree_cx:     dw 0
traffic_frame: times 18240 db 0
			; saved road background from rows 86 to 142
road_background: times 18240 db 0