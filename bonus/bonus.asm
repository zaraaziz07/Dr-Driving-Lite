; Dr. Driving Lite - BONUS: perspective Highway and readable instruments
[org 0x0100]
jmp start

NCARS       equ 5               ; number of traffic cars
CAR_P       equ 700             ; world length of the traffic loop (NCARS*140)
HIT_D       equ 70              ; a car this close in your lane = collision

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

            ; BONUS: wider perspective matching the city avenue.
            ; The road expands two pixels per side every scanline.
            sub si, 2
            add di, 2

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
            sub cx, si                 ; keep player centered at x=154

            mov si, 126                ; fixed player screen row
            sub si, [parking_y]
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

            ; BONUS: match the updated two-pixel road widening.
            sub si, 2
            add di, 2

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
            sub bx, di

            mov di, 126
            sub di, [parking_y]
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
            mov di, 53             ; original palette + city colours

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

            mov bx, 125
            mov dx, 126
            mov si, 71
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

            mov al, 34                  ; hedge y=66..75
            mov cx, 3200
            rep stosb

            mov al, 62                  ; asphalt y=76..199
            mov cx, 39680
            rep stosb
            call bonus_lot_details

            ; Draw lot obstacles relative to the moving first-person camera.
            mov byte [parking_camera_mode], 1
            call bonus_lot_lines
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



; -------------------- HAREEM BONUS: Highway skyline --------------------
; A fast VGA rectangle, used only for static bonus decorations and gauges.
; BX=x, DX=y, SI=width, BP=height, AL=colour (all coordinates on screen).
bonus_rect:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            push es

            push ax
            mov ax, dx
            mov di, 320
            mul di
            add ax, bx
            mov di, ax
            pop ax

            mov bx, si
            mov si, bp
            mov bp, 0xA000
            mov es, bp
            cld
bonus_rect_row:
            mov cx, bx
            rep stosb
            add di, 320
            sub di, bx
            dec si
            jnz bonus_rect_row

            pop es
            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; HAREEM BONUS: perspective city background.
; The tables describe the colored horizontal spans of the street drawn from
; perspective geometry. No external image file is required. Each row is
; decoded into the first 320 bytes of traffic_frame (temporary scratch).
; 1..127 = skip unchanged pixels from previous row; 129..255 = fill
; that many minus 128 pixels with the next palette byte; 0 ends a row.
; Center and left views are stored; right view mirrors the left view.
bonus_city:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            push ds
            push es
            push cs
            pop ds
            push cs
            pop es
            cld
            mov di, traffic_frame
            xor ax, ax
            mov cx, 160
            rep stosw

            mov byte [city_mirror], 0
            mov si, city_center_data
            cmp word [cam_cur], 0
            je city_select_done
            mov si, city_left_data
            jg city_select_done
            mov byte [city_mirror], 1
city_select_done:
            xor dx, dx                  ; current screen row, 0..166
city_decode_row:
            mov di, traffic_frame
            cmp byte [city_mirror], 0
            je city_read_command
            add di, 319
city_read_command:
            lodsb
            cmp al, 0
            je city_row_ready
            test al, 128
            jnz city_fill_span
            xor ah, ah                  ; unchanged span: keep previous row
            cmp byte [city_mirror], 0
            je city_skip_forward
            sub di, ax
            jmp city_read_command
city_skip_forward:
            add di, ax
            jmp city_read_command
city_fill_span:
            and al, 127
            xor ah, ah
            mov cx, ax
            lodsb                       ; AL = actual palette colour
            cmp byte [city_mirror], 0
            je city_fill_forward
            std
            rep stosb
            cld
            jmp city_read_command
city_fill_forward:
            rep stosb
            jmp city_read_command

city_row_ready:
            ; Rows 86..142 are saved as the clean traffic background.
            ; Draw cars/dashes onto a COPY of that background later.
            push si
            mov si, traffic_frame
            cmp dx, 86
            jb city_display_row
            cmp dx, 143
            jae city_display_row
            push dx
            mov ax, dx
            sub ax, 86
            mov bx, 320
            mul bx
            add ax, road_background
            mov di, ax
            pop dx
            mov cx, 160
            rep movsw
            jmp city_row_finished
city_display_row:
            push dx
            mov ax, dx
            mov bx, 320
            mul bx
            mov di, ax
            pop dx
            mov ax, 0xA000
            mov es, ax
            call city_copy_row
            push cs
            pop es
city_row_finished:
            pop si
            inc dx
            cmp dx, 167
            jae city_render_done
            jmp city_decode_row
city_render_done:
            cld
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

; SI = source row; DI = screen row; DX = y, ES=A000h.
; Keep fixed instruments/bonnet/steering intact during lane changes.
city_copy_row:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            cld
            cmp byte [city_initial], 0
            je city_copy_masked
            mov cx, 160
            rep movsw
            jmp city_copy_done
city_copy_masked:
            mov bp, si
            mov bx, dx
            shl bx, 1
            mov bx, [city_copy_table+bx]
            mov dx, di
city_copy_span:
            mov ax, [bx]
            mov cx, [bx+2]
            cmp cx, 0
            je city_copy_done
            add bx, 4
            mov si, bp
            add si, ax
            mov di, dx
            add di, ax
            mov ax, cx
            shr cx, 1
            rep movsw
            test al, 1
            jz city_copy_span
            movsb
            jmp city_copy_span
city_copy_done:
            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; Small dark panel keeps the score and distance readable against the city.
bonus_top_panel:
            push ax
            push bx
            push dx
            push si
            push bp
            mov bx, 2
            mov dx, 2
            mov si, 102
            mov bp, 17
            mov al, 68
            call bonus_rect
            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret

; ------------------ HAREEM BONUS: round speed dial ------------------
; Speedometer: 0-200 face with numeric speed and a responsive red needle.
; Shared dial: x=88..136, y=150..198, units to its right.
bonus_speed_dial:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            mov bx, 112
            call bonus_round_face
            mov al, [speed]
            mov [bonus_last_speed], al

            ; Five tick marks spanning 0 to 200 km/h.
            mov bx, 92
            mov dx, 179
            mov si, 2
            mov bp, 2
            mov al, 15
            call bonus_rect
            mov bx, 97
            mov dx, 159
            call bonus_rect
            mov bx, 111
            mov dx, 151
            call bonus_rect
            mov bx, 126
            mov dx, 159
            call bonus_rect
            mov bx, 130
            mov dx, 179
            call bonus_rect

            mov si, bonus_speed_zero
            mov bx, 95
            mov dx, 174
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text
            mov si, bonus_speed_hundred
            mov bx, 106
            mov dx, 153
            call draw_text
            mov si, bonus_speed_twohundred
            mov bx, 119
            mov dx, 174
            call draw_text

            call bonus_speed_needle

            ; A digital speed reading below the needle.
            mov si, str_speed
            mov bx, 101
            mov dx, 183
            mov al, COL_GOLD
            mov ah, 2
            mov cl, 0
            call draw_text
            mov si, str_kmh
            mov bx, 140                 ; units OUTSIDE the circular rim
            mov dx, 192
            mov al, 15
            mov ah, 1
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

; Draw the same 49-row circular face for either dashboard dial.
; BX = horizontal centre. All registers preserved.
bonus_round_face:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            mov [bonus_dial_center], bx
            xor di, di
            mov dx, 150
bonus_dial_row:
            xor ah, ah
            mov al, [bonus_dial_outer+di]
            mov bx, [bonus_dial_center]
            sub bx, ax
            mov si, ax
            shl si, 1
            inc si
            mov bp, 1
            mov al, 7
            call bonus_rect
            mov al, [bonus_dial_inner+di]
            cmp al, 255
            je bonus_dial_no_inner
            xor ah, ah
            mov bx, [bonus_dial_center]
            sub bx, ax
            mov si, ax
            shl si, 1
            inc si
            mov bp, 1
            mov al, 0
            call bonus_rect
bonus_dial_no_inner:
            inc dx
            inc di
            cmp di, 49
            jb bonus_dial_row

            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; 0-120 is the existing Highway speed range. The face extends to 200.
; The needle responds to every 5 km/h speed change.
bonus_speed_needle:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp

            mov al, [speed]
            xor ah, ah
            mov bl, 5
            div bl
            xor ah, ah
            mov si, ax
            mov bx, 112
            call bonus_round_needle

            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; SI = position index (0..40), BX = horizontal centre.
bonus_round_needle:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            mov [bonus_dial_center], bx
            mov al, [bonus_tip_x+si]
            xor ah, ah
            sub ax, 112
            mov di, ax                  ; tip x displacement
            mov al, [bonus_tip_y+si]
            xor ah, ah
            sub ax, 174
            mov bp, ax                  ; tip y displacement

            xor si, si
bonus_needle_step:
            mov ax, di
            imul si
            mov cx, 12
            idiv cx
            add ax, [bonus_dial_center]
            mov bx, ax

            mov ax, bp
            imul si
            idiv cx
            add ax, 174
            mov dx, ax

            push si
            push bp
            mov si, 1
            mov bp, 1
            mov al, 12                  ; red needle
            call bonus_rect
            pop bp
            pop si

            inc si
            cmp si, 13
            jb bonus_needle_step

            ; Bright centre of the pointer
            mov bx, [bonus_dial_center]
            dec bx
            mov dx, 173
            mov si, 3
            mov bp, 3
            mov al, COL_GOLD
            call bonus_rect

            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; ---------------- HAREEM BONUS: three lane arrows ----------------
bonus_lane_guide:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp

            ; Compact top lane-guide panel (separate from Zara's state text)
            mov bx, 202
            mov dx, 2
            mov si, 63
            mov bp, 27
            mov al, 7
            call bonus_rect

            mov bx, 204
            mov dx, 4
            mov si, 59
            mov bp, 23
            mov al, 0
            call bonus_rect

            mov di, 1
            mov cx, 214                 ; first arrow centre
bonus_lane_next:
            mov al, 7                   ; inactive grey
            push cx
            mov ax, di
            cmp al, [lane]
            jne bonus_lane_not_active
            mov al, COL_GOLD            ; current lane = highlighted gold
            jmp bonus_lane_draw
bonus_lane_not_active:
            mov al, 7
bonus_lane_draw:
            mov bx, cx
            call bonus_arrow
            pop cx

            mov si, di
            dec si
            shl si, 1
            add si, bonus_lane_numbers
            mov bx, cx
            dec bx
            mov dx, 21
            mov ax, di
            cmp al, [lane]
            mov al, 7
            jne bonus_lane_num
            mov al, COL_GOLD
bonus_lane_num:
            mov ah, 1
            mov cl, 0
            call draw_text
            ; draw_text restores cx, but we must use the saved centre:
            ; derive the next centre from lane number, not from text CL.
            mov ax, di
            mov bx, 18
            mul bx
            add ax, 214
            mov cx, ax
            inc di
            cmp di, 4
            jb bonus_lane_next

            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; BX = arrow centre, AL = arrow colour
bonus_arrow:
            push ax
            push bx
            push dx
            push si
            push bp

            sub bx, 1
            mov dx, 12
            mov si, 3
            mov bp, 7
            call bonus_rect

            sub bx, 3
            mov dx, 9
            mov si, 9
            mov bp, 2
            call bonus_rect

            inc bx
            mov dx, 7
            mov si, 7
            mov bp, 2
            call bonus_rect

            inc bx
            mov dx, 5
            mov si, 5
            mov bp, 2
            call bonus_rect

            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret

; digital speed box: gold "078" (2x size) and small "km/h"
draw_speedbox:
            cmp byte [game_mode], 0
            je bonus_speedbox_old
            call bonus_speed_dial
            ret
bonus_speedbox_old:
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
          draw_fuelbar:
            cmp byte [game_mode], 0
            je old_fuelbar
            call bonus_parking_fuel
            ret
old_fuelbar:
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


; Parking bonus: round E-F fuel gauge, reusing the speed dial helpers.
bonus_parking_fuel:
            push ax
            push bx
            push cx
            push dx
            push si
            push bp
            mov bx, 218
            call bonus_round_face
            mov si, str_e
            mov bx, 201
            mov dx, 176
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text
            mov si, str_f
            mov bx, 232
            call draw_text
            mov al, [fuel_remaining]
            xor ah, ah
            mov bx, 40
            mul bx
            mov bx, 56
            xor dx, dx
            div bx
            mov si, ax
            mov bx, 218
            call bonus_round_needle
            mov bx, 214
            mov dx, 184
            mov si, 6
            mov bp, 8
            mov al, COL_FUEL
            cmp byte [fuel_remaining], 7
            ja park_fuel_color
            mov al, 12
park_fuel_color:
            call bonus_rect
            mov bx, 220
            mov dx, 186
            mov si, 2
            mov bp, 5
            call bonus_rect
            mov bx, 215
            mov dx, 185
            mov si, 4
            mov bp, 3
            mov al, 0
            call bonus_rect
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
; Highway bonus: gear box at the bottom left and lane arrows at the top
bonus_highway_state:
            push ax
            mov al, 'D'
            cmp byte [reversing], 0
            je bhs_gear
            mov al, 'R'
bhs_gear:   mov [str_gear], al
            call parking_draw_gear
            call bonus_lane_guide
            pop ax
            ret
; show lane and gear in the sky at top right
show_state:
            cmp byte [game_mode], 1     ; Highway uses the bonus gear box
            jne old_state_text
            call bonus_highway_state
            ret
old_state_text:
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
            cmp byte [game_mode], 1
            jne bonus_gear_bg
            mov al, 68
bonus_gear_bg:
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

            ; Hareem bonus: top three-arrow lane guidance
            cmp byte [game_mode], 1
            jne bonus_state_done
            call bonus_lane_guide
bonus_state_done:
            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret



; redraw the complete game screen
draw_scene:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            push es
            mov ax, 0xA000
            mov es, ax
            xor di, di
            mov al, COL_DASH
            mov cx, 64000
            cld
            rep stosb

            mov byte [city_initial], 1
            call bonus_city             ; street, buildings and sidewalks
            call redraw_traffic         ; moving dashes and cars

            call draw_bonnet
            call draw_dashboard
            call draw_speedbox
            call draw_fuelbar	
            call bonus_parking_indicators			
            call bonus_top_panel
            call draw_timebar
            call draw_wheel
            call draw_topinfo
            call show_state
            mov byte [city_initial], 0

            pop es
            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret

; Compose the moving scene in RAM, then copy only the visible road rows.
redraw_traffic:
            push ax
            push cx
            push dx
            push si
            push di
            push ds
            push es
            push cs
            pop ds
            push cs
            pop es
            mov si, road_background
            mov di, traffic_frame
            mov cx, 9120
            cld
            rep movsw

            mov byte [car_buffer_mode], 1
            call draw_dashes
            call draw_traffic
            mov byte [car_buffer_mode], 0

            mov ax, 0xA000
            mov es, ax
            mov si, traffic_frame
            mov di, 27520
            mov dx, 86
city_traffic_row:
            call city_copy_row
            add si, 320
            add di, 320
            inc dx
            cmp dx, 143
            jb city_traffic_row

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
            cmp byte [game_mode], 0
            je bonus_digits_old
            push ax
            mov al, [speed]
            cmp al, [bonus_last_speed]
            pop ax
            je bonus_speed_unchanged
            call bonus_speed_dial
bonus_speed_unchanged:
            ret
bonus_digits_old:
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
            call scroll_step            ; NEW
            call redraw_traffic

tick_done:
            pop dx
            pop cx
            pop ax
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
            cmp byte [game_mode], 1
            jne bonus_score_bg
            mov al, 68
bonus_score_bg:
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
            cmp byte [game_mode], 0
            je old_fuel_level
            call bonus_parking_fuel
            ret
old_fuel_level:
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
            cmp byte [game_mode], 1
            jne bonus_dist_bg
            mov al, 68
bonus_dist_bg:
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
			mov byte [park_turn], 0
			mov word [cam_cur], 0
            mov word [cam_target], 0
            mov byte [reversing], 0
            mov word [score], 0
            mov word [distance], 0
            mov word [dist_acc], 0
            mov byte [time_remaining], 67
            mov byte [fuel_remaining], 28
            call reset_cars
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
           
            mov byte [parking_hit], 0
            mov byte [park_turn], 0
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
            mov bx, 92
            mov dx, 3
            mov si, 103
            mov bp, 15
            mov al, 0
            call draw_rect

            mov si, str_banner
            mov bx, 109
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
            call parking_draw_outline
            mov byte [parking_camera_mode], 0

            call draw_banner
            call parking_draw_score
            call draw_timebar
            call draw_speedbox
            call draw_fuelbar
            call draw_parking_wheel
            call parking_draw_gear
            call bonus_parking_lane
            call bonus_parking_indicators
            call parking_sensor_init
            call parking_draw_guide
            pop dx
            pop bx
            pop ax
            ret


; Parking bonus: a shaded hedge and a light curb across the lot.
; This routine works on screen or in the existing Parking buffer.
bonus_lot_details:
            push ax
            push bx
            push dx
            push si
            push bp
            xor bx, bx
            mov dx, 72
            mov si, 320
            mov bp, 4
            mov al, 63
            call draw_rect
            mov dx, 76
            mov bp, 2
            mov al, 69
            call draw_rect
            mov dx, 78
            mov bp, 1
            mov al, 15
            call draw_rect
            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret

; Two parking-space lines, behind the obstacles.
bonus_lot_lines:
            push ax
            push cx
            push dx
            push si
            push di
            mov dx, 91
            mov si, 88
            mov di, 232
lot_line_row:
            mov al, 54
            mov cx, si
            call draw_pixel
            mov cx, di
            call draw_pixel
            dec si
            inc di
            inc dx
            cmp dx, 132
            jb lot_line_row
            pop di
            pop si
            pop dx
            pop cx
            pop ax
            ret

; Thin alignment outline = the actual 12x16 collision box.
; Gold outside, green entirely inside, red after contact.
; It uses the same camera translation as the P bay, not a fake position.
parking_draw_outline:
            push ax
            push bx
            push dx
            push si
            push bp
            call parking_position_ready
            cmp al, 1
            mov al, COL_GOLD
            jne park_outline_color
            mov al, COL_FUEL
park_outline_color:
            cmp byte [parking_hit], 0
            je park_outline_draw
            mov al, 12
park_outline_draw:
            mov bx, [parking_x]
            mov dx, [parking_y]
            mov si, 12
            mov bp, 1
            call draw_rect
            add dx, 15
            call draw_rect
            mov dx, [parking_y]
            mov si, 1
            mov bp, 16
            call draw_rect
            add bx, 11
            call draw_rect
            pop bp
            pop si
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
            mov bx, 12
            mov dx, 174
            mov si, 26
            mov bp, 24
            mov al, 7
            call draw_rect
            mov bx, 14
            mov dx, 176
            mov si, 22
            mov bp, 20
            mov al, 0
            call draw_rect
            mov si, str_gear
            mov bx, 22
            mov dx, 181
            mov al, COL_FUEL
            cmp byte [reversing], 0
            je park_gear_color
            mov al, 12
park_gear_color:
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

; Small turn indicators and red hazard triangle; no new game rules.
bonus_parking_indicators:
            push ax
            push bx
            push dx
            push si
            push bp
            mov bx, 146
            mov dx, 175
            mov si, 13
            mov bp, 3
            mov al, 63
            cmp byte [park_turn], 1
            jne park_left_lamp
            mov al, COL_FUEL
park_left_lamp:
            call draw_rect
            mov bx, 149
            mov dx, 172
            mov si, 3
            mov bp, 9
            call draw_rect
            mov bx, 147
            mov dx, 174
            mov si, 2
            mov bp, 5
            call draw_rect
            mov bx, 178
            mov dx, 175
            mov si, 13
            mov bp, 3
            mov al, 63
            cmp byte [park_turn], 2
            jne park_right_lamp
            mov al, COL_FUEL
park_right_lamp:
            call draw_rect
            mov bx, 185
            mov dx, 172
            mov si, 3
            mov bp, 9
            call draw_rect
            mov bx, 188
            mov dx, 174
            mov si, 2
            mov bp, 5
            call draw_rect
            mov bx, 167
            mov dx, 171
            mov si, 1
            mov bp, 3
            mov al, 4
            call draw_rect
            mov bx, 165
            mov dx, 174
            mov si, 5
            mov bp, 2
            call draw_rect
            mov bx, 163
            mov dx, 176
            mov si, 9
            mov bp, 2
            call draw_rect
            pop bp
            pop si
            pop dx
            pop bx
            pop ax
            ret

; Parking lane guide indicates the left/centre/right region of the lot.
bonus_parking_lane:
            mov byte [lane], 2
            cmp word [parking_x], 107
            jae park_lane_right
            mov byte [lane], 1
            jmp park_lane_draw
park_lane_right:
            cmp word [parking_x], 213
            jb park_lane_draw
            mov byte [lane], 3
park_lane_draw:
            call bonus_lane_guide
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
            ; Parking uses the two adjacent Highway buffers as scratch.
            ; 77*320=24640 < 36480 total. Highway rebuilds both on entry.
            push cs
            pop es
            mov di, traffic_frame
            mov al, 34
            mov cx, 3200            ; hedge: 10 rows
            cld
            rep stosb
            mov al, 62
            mov cx, 21440           ; asphalt: 67 rows
            rep stosb
            call bonus_lot_details

            mov byte [parking_camera_mode], 1
            call bonus_lot_lines
            call draw_parking_bay
            call draw_parked_cars
            mov bx, 108
            mov dx, 102
            call draw_cone
            mov bx, 211
            mov dx, 102
            call draw_cone
            call parking_draw_outline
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
            mov cx, 106            ; columns 32..243, protect the wheel
            rep movsw
            add si, 76             ; 320 - (32 + 212) = 76
            add di, 76
            dec bx
            jnz park_copy_lower

            ; Sensor is below the moving scene. Refresh its reading only.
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
            cmp byte [park_turn], 0
            je park_tick_no_lamp
            mov byte [park_turn], 0
            call bonus_parking_indicators
park_tick_no_lamp:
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
            ; Keep the fixed sensor steady when its displayed value is unchanged.
            cmp al, [sensor_level_shown]
            jne park_sensor_refresh
            push ax
            mov ax, [sensor_dist]
            add ax, 5
            xor dx, dx
            mov bx, 10
            div bx
            cmp ax, [park_sensor_shown]
            pop ax
            je sensor_update_done
park_sensor_refresh:
            mov [sensor_level_shown], al
            mov ax, [sensor_dist]
            add ax, 5
            xor dx, dx
            mov bx, 10
            div bx
            mov [park_sensor_shown], ax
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

            ; Fixed sensor panel in the sky, below the parking guide.
            ; Rows 47..62 never overlap the bonnet or moving scenery.
            mov bx, 127
            mov dx, 47
            mov si, 66
            mov bp, 16
            mov al, 0
            call draw_rect

            mov si, str_sensor_readout
            mov bx, 136
            mov dx, 48
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text

            ; Eight segmented indicator lamps:
            ; green=3 illuminated, yellow=5, red=8.
            mov cx, 8
            mov bx, 130
sensor_block_loop:
            mov dx, 56
            mov si, 6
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
            add bx, 8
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


; True if the visible player outline is entirely inside the P bay.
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
            mov dx, 31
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
            mov dx, 33
            mov al, 14
            mov ah, 2
            mov cl, 0
            call draw_text
            jmp park_guide_done

park_guide_drive:
            mov si, str_park_drive
            mov bx, 142
            mov dx, 35
            mov al, 15
            mov ah, 1
            mov cl, 0
            call draw_text
            jmp park_guide_done

park_guide_hit:
            mov si, str_parking_hit
            mov bx, 149
            mov dx, 33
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
            mov dx, 45
            mov si, 136
            mov bp, 25
            mov al, 7
            call draw_rect

            mov bx, 94                 ; black centre
            mov dx, 47
            mov si, 132
            mov bp, 21
            mov al, 0
            call draw_rect

            mov si, str_parking_success
            mov bx, 100
            mov dx, 48
            mov al, COL_GOLD
            mov ah, 2
            mov cl, 0
            call draw_text

            mov si, str_end_options
            mov bx, 111
            mov dx, 61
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
            mov byte [park_turn], 0
            call bonus_parking_indicators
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
            mov byte [park_turn], 1
            call bonus_parking_lane
            call bonus_parking_indicators
            call parking_finish_move
park_left_end:
            jmp parking_loop

parking_right:
            cmp word [parking_x], 284
            jae park_right_end
            add word [parking_x], 4
            mov byte [park_turn], 2
            call bonus_parking_lane
            call bonus_parking_indicators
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
            push dx
            push si
            push di
            push bp

            mov ax, dx
            sub ax, 86
            mov bp, ax                  ; depth k
            shl ax, 1
            mov si, 150
            sub si, ax                 ; left road edge before camera shift
            mov ax, bp
            call get_shift
            add si, ax
            mov di, si

            mov ax, bp
            shl ax, 1
            shl ax, 1
            add ax, 20                  ; total width of the road
            push dx
            xor dx, dx
            mov bx, 3
            div bx
            add si, ax                  ; first divider = left + width / 3
            add di, ax
            add di, ax                  ; second divider = left + 2*width/3
            cmp dx, 2
            jb lp_div_ok
            inc di
lp_div_ok:  pop dx

            mov al, 15
            mov cx, si
            call draw_pixel
            mov cx, di
            call draw_pixel
            cmp dx, 108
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
            inc cx
            call draw_pixel
            mov cx, di
            dec cx
            call draw_pixel
lp_done:
            pop bp
            pop di
            pop si
            pop dx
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
            call buf_rect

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
            call buf_rect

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
rs_xset:    ; Keep roadside objects attached to the shifted road edges.
            mov ax, [tree_row]
            sub ax, 86
            call get_shift
            add bx, ax
            mov [tree_cx], bx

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
			
; Perspective camera: no shift at the distant horizon. At the
; bottom of the road, lane 1/3 moves the view about one lane width.
; The same shift is applied to road, dashes, cars and facades.
get_shift:
            push bx
            push dx
            shl ax, 1
            shl ax, 1
            add ax, 20                  ; total road width = 20 + 4*k
            imul word [cam_cur]
            mov bx, 24                  ; camera +8/-8 gives one lane width
            idiv bx
            pop dx
            pop bx
            ret

; AL = random lane 1..3 (from the BIOS timer)
random_lane:
            push bx
            push cx
            push dx
            mov ah, 0x00
            int 0x1A
            mov al, dl
            xor ah, ah
            mov bl, 3
            div bl                      ; ah = remainder 0..2
            mov al, ah
            inc al
            pop dx
            pop cx
            pop bx
            ret


; put all cars back to their starting place
reset_cars:
            push ax
            push bx
            push si

            xor bx, bx
rc_next:    mov al, [car_ln_init+bx]
            mov [car_ln+bx], al
            mov byte [car_hit+bx], 0
            mov si, bx
            shl si, 1
            mov ax, [car_d_init+si]
            mov [car_d+si], ax
            inc bx
            cmp bx, NCARS
            jb rc_next

            pop si
            pop bx
            pop ax
            ret


; move every car toward the player (same step as the road scenery),
; test for a hit, and send passed cars back to the far end
move_traffic:
            push ax
            push bx
            push si
            push di

            xor ax, ax
            mov al, [speed]
            mov bl, 5
            div bl
            xor ah, ah
            add ax, 12                  ; step = 12 + speed/5
            mov bx, ax

            xor si, si                  ; si = byte offset into car_d
mt_next:    sub [car_d+si], bx

            mov di, si
            shr di, 1                   ; di = car number
            cmp byte [car_hit+di], 0
            jne mt_pass
            mov al, [car_ln+di]
            cmp al, [lane]
            jne mt_pass
            cmp word [car_d+si], HIT_D
            ja mt_pass
            mov byte [car_hit+di], 1    ; hit counts once per pass
            push bx
            push si
            push di
            call apply_hit
            pop di
            pop si
            pop bx

mt_pass:    cmp word [car_d+si], 64
            ja mt_ok
            add word [car_d+si], CAR_P  ; passed us: back to the far end
            mov byte [car_hit+di], 0
            call random_lane
            mov [car_ln+di], al
mt_ok:      add si, 2
            cmp si, NCARS*2
            jb mt_next

            pop di
            pop si
            pop bx
            pop ax
            ret


; draw all cars into the buffer, farthest first
draw_traffic:
            push ax
            push bx
            push dx
            push si
            push di

            mov word [cr_last], 0xFFFF
            mov byte [cr_left], NCARS

dtr_next:   xor ax, ax                  ; ax = best (largest) distance so far
            xor si, si                  ; si = car number
dtr_scan:   mov di, si
            shl di, 1
            mov dx, [car_d+di]
            cmp dx, [cr_last]
            jae dtr_skip                ; already drawn
            cmp dx, ax
            jbe dtr_skip                ; not farther than the best
            mov ax, dx
            mov [cr_best], si
dtr_skip:   inc si
            cmp si, NCARS
            jb dtr_scan

            mov [cr_last], ax
            mov bx, [cr_best]
            call draw_one_car
            dec byte [cr_left]
            jnz dtr_next

            pop di
            pop si
            pop dx
            pop bx
            pop ax
            ret


; BX = car number: work out where it is on the road, then draw it
draw_one_car:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp

            mov al, [car_col+bx]
            mov [car_body], al
            mov al, [car_ln+bx]
            xor ah, ah
            mov [cr_lane], ax
            shl bx, 1
            mov cx, [car_d+bx]          ; cx = world distance

            cmp cx, 666
            ja dc_done                  ; too far to see
            cmp cx, 64
            jb dc_done                  ; already under the bonnet

            mov ax, 4000                ; ground row = 80 + 4000 / distance
            xor dx, dx
            div cx
            add ax, 80
            mov [cr_row], ax
            sub ax, 86
            mov [cr_k], ax              ; k = rows below the horizon

            mov bx, 12
            mul bx
            add ax, 60
            mov [cr_w9], ax             ; 60 + 12k (= 9 x lane width)

            xor dx, dx                  ; size in eighths = (60 + 8k) / 46
            mov bx, 46
            div bx
            cmp ax, 2
            jae dc_s_ok
            mov ax, 2
dc_s_ok:    mov [cr_s], ax
            mov [car_scale], al

            mov ax, [cr_k]              ; left edge of road = 150 - 2k
            shl ax, 1
            mov cx, 150
            sub cx, ax

            mov ax, [cr_lane]           ; centre of the car's lane
            shl ax, 1
            dec ax                      ; 2*lane - 1
            mul word [cr_w9]
            mov bx, 18
            xor dx, dx
            div bx                      ; (2*lane-1) * lane width / 2
            add cx, ax

            mov ax, [cr_k]              ; add the lane-change camera shift
            call get_shift
            add cx, ax

            mov ax, [cr_s]              ; left corner = centre - 31*size/16
            mov bx, 31
            mul bx
            shr ax, 1
            shr ax, 1
            shr ax, 1
            shr ax, 1
            sub cx, ax
            mov [car_target_x], cx

            mov ax, [cr_s]              ; top = ground row - 20*size/8
            mov bx, 20
            mul bx
            shr ax, 1
            shr ax, 1
            shr ax, 1
            mov bx, [cr_row]
            sub bx, ax
            mov [car_target_y], bx

            call draw_car_fast      
dc_done:    pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret


			
buf_rect:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp
            push es

            cmp bx, 0
            jge br_xr
            add si, bx                  ; cut off the part left of the screen
            xor bx, bx
br_xr:      mov cx, 320
            sub cx, bx
            jle br_done                 ; completely off the right side
            cmp si, cx
            jle br_xw
            mov si, cx                  ; cut off the part right of the screen
br_xw:      cmp si, 0
            jle br_done

            cmp dx, 86
            jge br_yb
            mov cx, 86
            sub cx, dx
            sub bp, cx                  ; cut off rows above the horizon
            mov dx, 86
br_yb:      mov cx, 143
            sub cx, dx
            jle br_done                 ; below the visible strip
            cmp bp, cx
            jle br_yh
            mov bp, cx
br_yh:      cmp bp, 0
            jle br_done

            push ax
            mov ax, dx
            sub ax, 86
            mov cx, 320
            mul cx
            add ax, bx
            add ax, traffic_frame
            mov di, ax                  ; di = traffic_frame + (y-86)*320 + x
            pop ax

            push cs
            pop es
            cld
br_row:     mov cx, si
            rep stosb
            add di, 320
            sub di, si
            dec bp
            jnz br_row

br_done:    pop es
            pop bp
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            ret


; AL = coordinate inside the car picture  ->  AX = AL * size / 8
cf_scale:
            push dx
            xor ah, ah
            mul word [cr_s]
            shr ax, 1
            shr ax, 1
            shr ax, 1
            pop dx
            ret


; draw the current car as 8 scaled rectangles straight into the buffer
; uses cr_s (size in eighths), car_target_x/y (top-left) and car_body
draw_car_fast:
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push bp

            mov di, car_parts
            mov cx, 12                  ; number of rectangles

cf_next:    mov al, [di+1]              ; left
            call cf_scale
            add ax, [car_target_x]
            mov [cf_x1], ax
            mov al, [di+2]              ; right
            call cf_scale
            add ax, [car_target_x]
            mov [cf_x2], ax
            mov al, [di+3]              ; top
            call cf_scale
            add ax, [car_target_y]
            mov [cf_y1], ax
            mov al, [di+4]              ; bottom
            call cf_scale
            add ax, [car_target_y]
            mov [cf_y2], ax

            mov si, [cf_x2]
            sub si, [cf_x1]             ; width, at least 1
            jg cf_wok
            mov si, 1
cf_wok:     mov bp, [cf_y2]
            sub bp, [cf_y1]             ; height, at least 1
            jg cf_hok
            mov bp, 1
cf_hok:     mov al, [di]                ; 0 = body colour
            cmp al, 0
            jne cf_col
            mov al, [car_body]
cf_col:     mov bx, [cf_x1]
            mov dx, [cf_y1]
            call buf_rect

            add di, 5
            dec cx
            jnz cf_next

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
; light the indicator for the side we moved to, and remember the time
turn_lamp_on:
            push ax
            push cx
            push dx
            mov ah, 0x00
            int 0x1A
            mov [turn_tick], dx
            call bonus_parking_indicators
            pop dx
            pop cx
            pop ax
            ret

; switch the indicator off about half a second after the lane change
indicator_tick:
            push ax
            push cx
            push dx
            cmp byte [park_turn], 0
            je it_done
            mov ah, 0x00
            int 0x1A
            mov ax, dx
            sub ax, [turn_tick]
            cmp ax, 9
            jb it_done
            mov byte [park_turn], 0
            call bonus_parking_indicators
it_done:    pop dx
            pop cx
            pop ax
            ret
; One key press changes exactly one lane and updates the complete street
; once. No repeated frame redraws with mismatched camera positions.
lane_slide:
            push ax
            mov al, 2
            sub al, [lane]
            cbw
            shl ax, 1
            shl ax, 1
            shl ax, 1
            mov [cam_target], ax
            mov [cam_cur], ax
            call bonus_city
            call redraw_traffic
            pop ax
            ret

; Test for a car immediately when changing into its lane.
; Reuse the existing once-per-car collision penalty and HIT_D threshold.
check_lane_collision:
            push ax
            push bx
            push si

            xor bx, bx                 ; car index
            xor si, si                 ; offset in car_d (words)
cl_next:
            cmp byte [car_hit+bx], 0
            jne cl_advance
            mov al, [car_ln+bx]
            cmp al, [lane]
            jne cl_advance
            mov ax, [car_d+si]
            cmp ax, HIT_D
            ja cl_advance
            cmp ax, 64
            jb cl_advance

            mov byte [car_hit+bx], 1
            push bx
            push si
            call apply_hit
            pop si
            pop bx

cl_advance:
            inc bx
            add si, 2
            cmp bx, NCARS
            jb cl_next

            pop si
            pop bx
            pop ax
            ret
			
; main keyboard loop
main_loop:
            call time_tick
            call fuel_tick
            call distance_tick
            call indicator_tick			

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
            call check_lane_collision
            call show_state
            call lane_slide
            mov byte [park_turn], 1     ; left indicator
            call turn_lamp_on		
            jmp main_loop

move_right:                             ; ZARA
            cmp byte [lane], 3          ; already in lane 3: ignore
            je main_loop
            inc byte [lane]
            call check_lane_collision
            call show_state
            call lane_slide
            mov byte [park_turn], 2     ; right indicator
            call turn_lamp_on		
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


; Hareem bonus: 49 rows, radius 24, centre (112,174).
bonus_dial_outer:
            db 0, 6, 9, 11, 13, 14, 15, 16, 17, 18, 19, 20, 20, 21, 21, 22, 22, 22, 23, 23, 23, 23, 23, 23
            db 24, 23, 23, 23, 23, 23, 23, 22, 22, 22, 21, 21, 20, 20, 19, 18, 17, 16, 15, 14, 13, 11, 9, 6
            db 0
bonus_dial_inner:
            db 255, 255, 0, 6, 9, 11, 12, 13, 15, 16, 16, 17, 18, 19, 19, 20, 20, 20, 21, 21, 21, 21, 21, 21
            db 22, 21, 21, 21, 21, 21, 21, 20, 20, 20, 19, 19, 18, 17, 16, 16, 15, 13, 12, 11, 9, 6, 0, 255
            db 255
; Needle endpoints for every 5 km/h.
bonus_tip_x:
            db 97, 97, 96, 96, 96, 96, 96, 97, 97, 98, 99, 99, 100, 102, 103, 104, 106, 107, 109, 110, 112, 114, 115, 117
            db 118, 120, 121, 122, 124, 125, 125, 126, 127, 127, 128, 128, 128, 128, 128, 127, 127
bonus_tip_y:
            db 181, 179, 178, 176, 175, 173, 171, 170, 168, 167, 165, 164, 163, 162, 161, 160, 159, 159, 158, 158, 158, 158, 158, 159
            db 159, 160, 161, 162, 163, 164, 165, 167, 168, 170, 171, 173, 175, 176, 178, 179, 181

bonus_dial_center: dw 112
bonus_last_speed: db 255
park_turn: db 0
park_sensor_shown: dw 65535
bonus_speed_zero: db '0',0
bonus_speed_hundred: db '100',0
bonus_speed_twohundred: db '200',0
bonus_lane_numbers: db '1',0,'2',0,'3',0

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
            db 64, 46, 44, 41    ; bonus warm grey stone wall
            db 65, 35, 42, 51    ; bonus blue-grey shadow wall
            db 66, 13, 25, 39    ; bonus dark blue window glass
            db 67, 50, 50, 49    ; bonus pale building side wall
            db 68, 22, 24, 30    ; bonus charcoal shadow
            db 69, 43, 45, 48    ; bonus grey sidewalk/pavement
            db 70, 61, 57, 39
            db 71, 25, 20, 16
            db 72, 33, 36, 39
            db 73, 16, 17, 19
            db 74, 17, 18, 20
            db 75, 49, 51, 52
            db 76, 29, 32, 37
            db 77, 28, 40, 55
            db 78, 42, 52, 61
            db 79, 55, 55, 53
            db 80, 26, 40, 54
            db 81, 28, 42, 55
            db 82, 30, 43, 56
            db 83, 32, 45, 57
            db 84, 34, 47, 58
            db 85, 35, 48, 58
            db 86, 37, 50, 59
            db 87, 39, 52, 60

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
turn_tick: dw 0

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
; Highway city state (the shared frame buffers remain unchanged).
city_initial: db 0
city_mirror: db 0
; Screen rows -> safe copy spans (start column, length), terminated by 0,0.
city_copy_table:
            dw city_span_0, city_span_0, city_span_1, city_span_2, city_span_2, city_span_2, city_span_2, city_span_2
            dw city_span_2, city_span_2, city_span_2, city_span_1, city_span_1, city_span_1, city_span_1, city_span_1
            dw city_span_1, city_span_1, city_span_1, city_span_3, city_span_3, city_span_4, city_span_4, city_span_4
            dw city_span_4, city_span_4, city_span_4, city_span_4, city_span_4, city_span_5, city_span_5, city_span_5
            dw city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5
            dw city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5
            dw city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5
            dw city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5
            dw city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5
            dw city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5
            dw city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5
            dw city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5
            dw city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5
            dw city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5
            dw city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5
            dw city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5
            dw city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5, city_span_5
            dw city_span_6, city_span_7, city_span_8, city_span_9, city_span_10, city_span_11, city_span_12, city_span_13
            dw city_span_14, city_span_15, city_span_16, city_span_17, city_span_18, city_span_19, city_span_20, city_span_21
            dw city_span_22, city_span_23, city_span_24, city_span_25, city_span_26, city_span_27, city_span_28, city_span_29
            dw city_span_30, city_span_31, city_span_32, city_span_33, city_span_34, city_span_35, city_span_36
city_span_0: dw 0, 320, 0, 0
city_span_1: dw 0, 2, 104, 98, 265, 55, 0, 0
city_span_2: dw 0, 2, 104, 98, 265, 3, 316, 4, 0, 0
city_span_3: dw 0, 202, 265, 55, 0, 0
city_span_4: dw 0, 8, 14, 188, 265, 55, 0, 0
city_span_5: dw 0, 8, 14, 306, 0, 0
city_span_6: dw 0, 8, 14, 277, 310, 10, 0, 0
city_span_7: dw 0, 8, 14, 274, 313, 7, 0, 0
city_span_8: dw 0, 8, 14, 271, 316, 4, 0, 0
city_span_9: dw 0, 8, 14, 268, 319, 1, 0, 0
city_span_10: dw 0, 8, 14, 266, 0, 0
city_span_11: dw 0, 279, 0, 0
city_span_12: dw 0, 277, 0, 0
city_span_13: dw 0, 130, 191, 85, 0, 0
city_span_14: dw 0, 116, 205, 69, 0, 0
city_span_15: dw 0, 105, 216, 57, 292, 17, 0, 0
city_span_16: dw 0, 96, 225, 47, 289, 23, 0, 0
city_span_17: dw 0, 88, 233, 38, 287, 27, 0, 0
city_span_18: dw 0, 81, 240, 30, 285, 31, 0, 0
city_span_19: dw 0, 75, 246, 23, 283, 35, 0, 0
city_span_20: dw 0, 69, 252, 16, 281, 39, 0, 0
city_span_21: dw 0, 63, 258, 9, 280, 40, 0, 0
city_span_22: dw 0, 58, 263, 3, 279, 41, 0, 0
city_span_23: dw 0, 53, 277, 43, 0, 0
city_span_24: dw 0, 48, 276, 44, 0, 0
city_span_25: dw 0, 43, 278, 42, 0, 0
city_span_26: dw 0, 39, 282, 38, 0, 0
city_span_27: dw 0, 35, 286, 34, 0, 0
city_span_28: dw 0, 30, 291, 29, 0, 0
city_span_29: dw 0, 26, 295, 25, 0, 0
city_span_30: dw 0, 22, 299, 21, 0, 0
city_span_31: dw 0, 19, 302, 18, 0, 0
city_span_32: dw 0, 15, 306, 14, 0, 0
city_span_33: dw 0, 11, 310, 10, 0, 0
city_span_34: dw 0, 8, 313, 7, 0, 0
city_span_35: dw 0, 4, 317, 3, 0, 0
city_span_36: dw 0, 1, 0, 0

; Row-delta span data for the two perspective backgrounds.
city_center_data:
            db 132, 65, 141, 66, 134, 65, 131, 76, 130, 67, 138, 66, 135, 67, 129, 66, 142, 67, 131, 76, 137, 65, 134, 75
            db 255, 80, 165, 80, 134, 75, 137, 65, 131, 76, 142, 67, 129, 66, 135, 67, 138, 66, 130, 67, 131, 76, 134, 65
            db 141, 66, 132, 65, 0, 46, 129, 66, 25, 129, 65, 5, 129, 75, 127, 35, 134, 75, 138, 65, 16, 130, 66, 0
            db 47, 130, 66, 24, 129, 65, 5, 129, 75, 127, 33, 134, 75, 139, 65, 14, 132, 66, 0, 49, 129, 66, 24, 129
            db 65, 5, 129, 75, 127, 31, 134, 75, 140, 65, 13, 133, 66, 0, 50, 129, 66, 24, 129, 65, 5, 129, 75, 127
            db 29, 134, 75, 141, 65, 12, 134, 66, 0, 51, 129, 66, 12, 129, 70, 11, 129, 65, 5, 129, 75, 127, 27, 134
            db 75, 140, 65, 129, 70, 12, 135, 66, 0, 52, 130, 66, 11, 129, 70, 11, 129, 65, 5, 129, 75, 127, 25, 134
            db 75, 140, 65, 130, 70, 10, 137, 66, 0, 54, 129, 66, 11, 130, 70, 10, 129, 65, 5, 129, 75, 127, 23, 134
            db 75, 139, 65, 132, 70, 9, 138, 66, 0, 4, 130, 65, 22, 130, 67, 38, 129, 70, 10, 130, 65, 4, 129, 75
            db 127, 21, 133, 75, 140, 65, 133, 70, 34, 132, 67, 20, 134, 65, 0, 6, 130, 65, 22, 130, 67, 37, 130, 70
            db 10, 129, 65, 4, 129, 75, 127, 19, 133, 75, 139, 65, 135, 70, 32, 134, 67, 18, 136, 65, 0, 8, 130, 65
            db 22, 129, 67, 38, 129, 70, 10, 129, 65, 4, 129, 75, 127, 17, 133, 75, 139, 65, 136, 70, 31, 135, 67, 16
            db 138, 65, 0, 10, 130, 65, 21, 130, 67, 48, 129, 65, 4, 255, 81, 145, 81, 4, 140, 65, 37, 137, 67, 14
            db 140, 65, 0, 12, 130, 65, 21, 130, 67, 47, 129, 65, 127, 23, 141, 65, 35, 139, 67, 12, 142, 65, 0, 14
            db 130, 65, 21, 136, 67, 40, 129, 65, 127, 21, 142, 65, 34, 140, 67, 10, 144, 65, 0, 16, 135, 65, 63, 129
            db 65, 127, 19, 143, 65, 55, 145, 65, 0, 76, 129, 66, 10, 129, 65, 129, 76, 127, 15, 129, 76, 139, 65, 129
            db 66, 0, 77, 129, 66, 11, 129, 76, 127, 13, 130, 76, 10, 130, 66, 0, 45, 130, 67, 31, 130, 66, 10, 129
            db 75, 127, 11, 129, 75, 10, 132, 66, 29, 149, 67, 0, 28, 129, 70, 18, 129, 67, 32, 129, 66, 10, 129, 75
            db 127, 9, 130, 75, 9, 133, 66, 28, 147, 67, 129, 70, 0, 29, 130, 70, 17, 130, 67, 31, 130, 66, 9, 129
            db 75, 127, 7, 131, 75, 7, 135, 66, 26, 147, 67, 131, 70, 0, 31, 130, 70, 17, 129, 67, 13, 129, 65, 18
            db 129, 66, 9, 129, 75, 127, 5, 132, 75, 6, 136, 66, 11, 130, 65, 12, 146, 67, 133, 70, 0, 33, 129, 70
            db 17, 130, 67, 12, 130, 65, 23, 129, 64, 3, 129, 75, 127, 3, 132, 75, 129, 64, 23, 132, 65, 10, 147, 67
            db 134, 70, 0, 34, 130, 70, 17, 129, 67, 13, 129, 65, 23, 129, 64, 3, 129, 75, 255, 82, 129, 82, 132, 75
            db 130, 64, 22, 133, 65, 9, 146, 67, 136, 70, 0, 4, 129, 66, 31, 130, 70, 16, 134, 67, 8, 130, 65, 22
            db 129, 64, 3, 129, 75, 126, 132, 75, 131, 64, 20, 135, 65, 8, 145, 67, 138, 70, 23, 129, 66, 0, 5, 130
            db 66, 63, 129, 65, 22, 129, 64, 3, 129, 75, 124, 132, 75, 132, 64, 19, 136, 65, 56, 131, 66, 0, 7, 131
            db 66, 61, 133, 65, 18, 129, 64, 3, 130, 75, 120, 133, 75, 133, 64, 18, 137, 65, 53, 134, 66, 0, 10, 130
            db 66, 33, 129, 66, 49, 129, 64, 4, 129, 75, 118, 133, 75, 134, 64, 44, 129, 66, 33, 136, 66, 0, 12, 131
            db 66, 31, 130, 66, 48, 130, 64, 3, 129, 75, 116, 132, 75, 136, 64, 42, 131, 66, 30, 139, 66, 0, 15, 130
            db 66, 31, 130, 66, 14, 129, 66, 11, 129, 65, 21, 129, 64, 3, 129, 75, 114, 132, 75, 137, 64, 13, 140, 65
            db 129, 66, 14, 133, 66, 28, 141, 66, 0, 50, 129, 66, 14, 130, 66, 10, 130, 65, 20, 129, 64, 3, 129, 75
            db 112, 132, 75, 138, 64, 11, 140, 65, 131, 66, 13, 134, 66, 0, 51, 130, 66, 14, 129, 66, 11, 129, 65, 10
            db 129, 66, 9, 129, 64, 3, 129, 75, 110, 132, 75, 138, 64, 129, 66, 10, 140, 65, 132, 66, 11, 136, 66, 0
            db 53, 130, 66, 13, 130, 66, 10, 130, 65, 9, 129, 66, 9, 129, 64, 3, 129, 75, 108, 132, 75, 138, 64, 130
            db 66, 8, 140, 65, 134, 66, 9, 138, 66, 0, 70, 130, 66, 10, 129, 65, 9, 129, 66, 9, 129, 64, 3, 129
            db 75, 106, 132, 75, 138, 64, 131, 66, 7, 139, 65, 136, 66, 0, 83, 133, 65, 5, 130, 66, 8, 130, 64, 2
            db 129, 75, 232, 83, 131, 75, 138, 64, 133, 66, 6, 140, 65, 0, 95, 129, 66, 9, 129, 64, 2, 129, 75, 102
            db 131, 75, 138, 64, 134, 66, 0, 76, 129, 66, 29, 129, 64, 106, 139, 64, 19, 129, 66, 0, 77, 130, 66, 28
            db 129, 64, 104, 140, 64, 17, 131, 66, 0, 79, 129, 66, 20, 129, 66, 7, 129, 64, 102, 136, 64, 129, 66, 20
            db 132, 66, 0, 28, 131, 67, 49, 130, 66, 19, 129, 66, 116, 130, 66, 18, 134, 66, 45, 133, 67, 0, 31, 131
            db 67, 48, 130, 66, 18, 129, 66, 114, 131, 66, 16, 136, 66, 42, 136, 67, 0, 34, 131, 67, 66, 130, 66, 110
            db 133, 66, 63, 139, 67, 0, 37, 136, 67, 45, 130, 64, 13, 129, 66, 108, 134, 66, 8, 130, 64, 52, 140, 67
            db 0, 92, 129, 64, 16, 129, 75, 100, 129, 75, 16, 131, 64, 0, 93, 130, 64, 14, 129, 76, 129, 75, 98, 129
            db 75, 129, 76, 14, 133, 64, 0, 45, 131, 67, 16, 130, 65, 29, 133, 64, 11, 130, 75, 222, 84, 131, 75, 14
            db 134, 64, 24, 131, 65, 15, 150, 67, 0, 48, 131, 67, 15, 131, 65, 44, 129, 75, 92, 132, 75, 41, 134, 65
            db 12, 153, 67, 0, 51, 131, 67, 15, 130, 65, 19, 129, 66, 19, 129, 67, 3, 129, 75, 90, 132, 75, 129, 67
            db 19, 129, 66, 19, 136, 65, 9, 156, 67, 0, 54, 134, 67, 11, 133, 65, 15, 130, 66, 7, 130, 64, 9, 129
            db 67, 3, 129, 75, 88, 132, 75, 130, 67, 8, 137, 64, 131, 66, 18, 137, 65, 8, 157, 67, 0, 28, 129, 66
            db 64, 129, 66, 8, 129, 64, 9, 129, 67, 3, 130, 75, 84, 133, 75, 131, 67, 7, 137, 64, 132, 66, 61, 129
            db 66, 0, 29, 131, 66, 44, 130, 65, 16, 130, 66, 7, 130, 64, 8, 130, 67, 3, 129, 75, 82, 132, 75, 133
            db 67, 5, 137, 64, 134, 66, 12, 143, 65, 31, 132, 66, 0, 4, 132, 65, 24, 131, 66, 43, 131, 65, 24, 132
            db 64, 6, 129, 67, 3, 129, 75, 4, 129, 76, 70, 129, 76, 4, 132, 75, 134, 67, 4, 138, 64, 15, 146, 65
            db 28, 135, 66, 20, 136, 65, 0, 8, 132, 65, 23, 131, 66, 43, 130, 65, 17, 129, 66, 9, 129, 66, 5, 129
            db 67, 3, 129, 75, 4, 129, 76, 68, 130, 76, 3, 132, 75, 134, 67, 129, 66, 9, 129, 66, 17, 148, 65, 25
            db 138, 66, 16, 140, 65, 0, 12, 132, 65, 48, 129, 66, 18, 133, 65, 13, 130, 66, 8, 129, 66, 5, 130, 67
            db 2, 130, 75, 3, 129, 75, 66, 129, 75, 3, 132, 75, 135, 67, 130, 66, 7, 131, 66, 16, 147, 65, 129, 66
            db 48, 144, 65, 0, 16, 135, 65, 22, 129, 66, 19, 131, 66, 35, 129, 66, 8, 130, 66, 5, 129, 67, 3, 129
            db 75, 3, 129, 75, 64, 130, 75, 2, 132, 75, 134, 67, 132, 66, 6, 132, 66, 32, 132, 66, 18, 129, 66, 28
            db 145, 65, 0, 46, 132, 66, 18, 132, 66, 32, 130, 66, 8, 129, 66, 5, 129, 67, 3, 129, 75, 1, 129, 65
            db 1, 129, 75, 62, 130, 75, 129, 65, 1, 132, 75, 134, 67, 133, 66, 4, 134, 66, 28, 136, 66, 14, 133, 66
            db 0, 50, 133, 66, 66, 130, 67, 4, 129, 65, 1, 129, 75, 188, 85, 130, 75, 130, 65, 3, 136, 67, 60, 138
            db 66, 0, 76, 129, 66, 41, 129, 66, 4, 129, 67, 4, 130, 65, 130, 75, 56, 130, 75, 132, 65, 2, 133, 67
            db 129, 66, 41, 129, 66, 0, 77, 131, 66, 10, 131, 64, 26, 130, 66, 3, 129, 67, 1, 129, 66, 3, 129, 65
            db 1, 129, 75, 54, 130, 75, 132, 65, 129, 66, 1, 132, 67, 131, 66, 25, 131, 64, 10, 132, 66, 0, 80, 132
            db 66, 9, 130, 64, 15, 130, 67, 9, 130, 66, 4, 129, 66, 3, 129, 65, 1, 129, 75, 52, 130, 75, 132, 65
            db 130, 66, 3, 133, 66, 6, 130, 67, 15, 133, 64, 6, 136, 66, 0, 95, 133, 64, 12, 130, 67, 14, 130, 66
            db 2, 129, 65, 1, 129, 75, 50, 130, 75, 131, 65, 132, 66, 12, 132, 67, 14, 134, 64, 0, 114, 132, 67, 15
            db 129, 65, 1, 129, 75, 48, 130, 75, 132, 65, 15, 133, 67, 0, 100, 133, 64, 5, 129, 66, 20, 129, 66, 2
            db 129, 65, 50, 131, 65, 129, 66, 20, 129, 66, 5, 143, 64, 0, 90, 129, 66, 14, 132, 64, 2, 130, 66, 5
            db 130, 67, 12, 129, 66, 2, 129, 65, 48, 131, 65, 130, 66, 11, 135, 67, 131, 66, 4, 143, 64, 129, 66, 0
            db 91, 130, 66, 20, 130, 66, 5, 130, 67, 4, 131, 65, 4, 130, 66, 50, 132, 66, 2, 131, 65, 4, 135, 67
            db 133, 66, 17, 131, 66, 0, 93, 131, 66, 22, 129, 66, 3, 131, 67, 4, 130, 65, 59, 132, 65, 3, 132, 67
            db 129, 66, 22, 134, 66, 0, 100, 129, 66, 18, 130, 66, 5, 129, 66, 66, 129, 66, 5, 131, 66, 17, 129, 66
            db 0, 4, 129, 66, 96, 133, 66, 15, 130, 66, 4, 131, 66, 1, 130, 65, 3, 176, 86, 3, 131, 65, 132, 66
            db 3, 133, 66, 12, 134, 66, 95, 129, 66, 0, 5, 140, 66, 47, 132, 65, 63, 129, 66, 1, 129, 65, 52, 130
            db 65, 129, 66, 63, 133, 65, 46, 141, 66, 0, 28, 137, 67, 31, 131, 65, 61, 129, 66, 1, 130, 65, 129, 76
            db 46, 129, 76, 1, 130, 65, 130, 66, 60, 136, 65, 26, 139, 67, 0, 37, 136, 67, 26, 137, 65, 30, 132, 67
            db 19, 130, 66, 2, 129, 75, 44, 129, 75, 2, 132, 66, 17, 132, 67, 30, 145, 65, 25, 140, 67, 0, 45, 137
            db 67, 26, 131, 65, 31, 132, 67, 8, 131, 65, 8, 130, 67, 129, 75, 40, 129, 75, 130, 67, 8, 131, 65, 11
            db 133, 67, 27, 148, 65, 9, 156, 67, 0, 54, 134, 67, 23, 133, 65, 30, 132, 67, 7, 130, 65, 6, 129, 66
            db 1, 130, 67, 129, 75, 36, 129, 75, 131, 67, 129, 66, 7, 132, 65, 4, 140, 67, 26, 149, 65, 8, 157, 67
            db 0, 110, 133, 66, 7, 131, 67, 1, 129, 66, 4, 131, 65, 4, 130, 66, 1, 130, 67, 129, 75, 32, 129, 75
            db 131, 67, 131, 66, 3, 135, 65, 129, 66, 3, 136, 67, 133, 66, 0, 90, 133, 64, 23, 129, 66, 8, 131, 66
            db 4, 130, 65, 5, 129, 66, 1, 129, 67, 130, 75, 28, 130, 75, 130, 67, 129, 66, 6, 133, 65, 132, 66, 7
            db 129, 66, 23, 133, 64, 0, 95, 133, 64, 19, 132, 66, 8, 129, 66, 10, 130, 66, 130, 67, 7, 142, 78, 7
            db 130, 67, 131, 66, 9, 129, 66, 8, 133, 66, 22, 134, 64, 0, 100, 137, 64, 23, 131, 66, 3, 131, 67, 39
            db 130, 67, 3, 132, 66, 25, 144, 64, 0, 64, 136, 66, 4, 129, 66, 61, 130, 66, 2, 129, 67, 34, 129, 67
            db 2, 131, 66, 60, 129, 66, 4, 136, 66, 0, 77, 135, 66, 58, 130, 66, 2, 135, 87, 14, 135, 87, 3, 130
            db 66, 57, 136, 66, 0, 126, 133, 65, 6, 130, 67, 42, 130, 67, 7, 132, 65, 0, 28, 138, 66, 7, 138, 66
            db 35, 134, 66, 4, 134, 66, 4, 140, 67, 9, 133, 65, 1, 131, 66, 2, 129, 67, 34, 129, 67, 3, 130, 66
            db 2, 137, 65, 4, 140, 67, 4, 134, 66, 4, 134, 66, 35, 138, 66, 7, 138, 66, 0, 122, 131, 67, 1, 132
            db 66, 1, 132, 66, 7, 130, 66, 33, 130, 66, 6, 132, 66, 1, 132, 66, 3, 141, 67, 0, 127, 127, 0, 110
            db 133, 66, 3, 133, 66, 14, 132, 67, 131, 70, 32, 131, 70, 1, 131, 67, 14, 133, 66, 3, 133, 66, 0, 127
            db 10, 131, 66, 40, 131, 66, 127, 0, 127, 18, 129, 79, 28, 129, 79, 127, 0, 127, 4, 132, 65, 129, 79, 5
            db 129, 67, 132, 79, 29, 131, 79, 130, 67, 4, 129, 79, 133, 65, 127, 0, 126, 133, 65, 133, 79, 1, 129, 67
            db 131, 79, 133, 71, 130, 69, 130, 72, 129, 15, 146, 73, 129, 15, 130, 72, 130, 69, 133, 71, 131, 79, 129, 67
            db 2, 132, 79, 1, 132, 65, 0, 119, 134, 67, 3, 132, 79, 132, 71, 1, 129, 79, 136, 71, 130, 72, 129, 15
            db 150, 73, 129, 15, 130, 72, 5, 131, 71, 129, 79, 1, 132, 71, 1, 131, 79, 5, 132, 67, 0, 101, 136, 64
            db 9, 134, 67, 129, 79, 1, 131, 79, 135, 71, 1, 134, 71, 129, 69, 130, 72, 129, 15, 154, 73, 129, 15, 130
            db 72, 129, 69, 5, 129, 71, 5, 131, 71, 1, 130, 79, 1, 129, 79, 5, 132, 67, 9, 133, 64, 0, 77, 139
            db 65, 3, 146, 64, 1, 138, 67, 133, 79, 1, 138, 71, 5, 129, 69, 130, 72, 129, 15, 158, 73, 129, 15, 130
            db 72, 129, 69, 12, 131, 71, 2, 132, 79, 5, 133, 67, 9, 138, 64, 7, 135, 65, 0, 76, 140, 65, 2, 147
            db 64, 7, 137, 79, 13, 129, 69, 131, 72, 129, 15, 162, 73, 129, 15, 131, 72, 129, 69, 18, 132, 79, 25, 129
            db 64, 13, 133, 65, 0, 64, 152, 65, 20, 129, 79, 3, 137, 79, 132, 71, 12, 131, 72, 129, 15, 166, 73, 129
            db 15, 1, 130, 72, 12, 132, 71, 5, 132, 79, 3, 129, 79, 36, 137, 65, 0, 4, 147, 65, 78, 136, 79, 1
            db 135, 79, 136, 71, 8, 129, 65, 129, 69, 131, 72, 129, 15, 170, 73, 129, 15, 1, 130, 72, 129, 69, 129, 65
            db 12, 132, 71, 5, 130, 79, 2, 135, 79, 84, 145, 65, 0, 94, 143, 79, 4, 140, 71, 5, 130, 65, 129, 69
            db 131, 72, 129, 15, 174, 73, 129, 15, 1, 130, 72, 129, 69, 130, 65, 13, 132, 71, 12, 135, 79, 0, 87, 129
            db 79, 2, 142, 79, 133, 71, 1, 143, 71, 3, 129, 65, 129, 69, 132, 72, 129, 15, 178, 73, 129, 15, 1, 131
            db 72, 129, 69, 129, 65, 15, 131, 71, 1, 133, 71, 10, 132, 79, 2, 129, 79, 0, 46, 142, 67, 20, 136, 79
            db 10, 139, 71, 17, 129, 65, 129, 69, 132, 72, 129, 15, 182, 73, 129, 15, 2, 130, 72, 129, 69, 129, 65, 22
            db 134, 71, 11, 135, 79, 25, 137, 67, 0, 45, 143, 67, 13, 143, 79, 5, 144, 71, 14, 130, 67, 1, 132, 72
            db 129, 15, 186, 73, 129, 15, 2, 130, 72, 1, 130, 67, 25, 133, 71, 13, 135, 79, 27, 136, 67, 0, 29, 159
            db 67, 6, 150, 79, 2, 147, 71, 11, 131, 67, 129, 69, 132, 72, 129, 15, 190, 73, 129, 15, 2, 130, 72, 129
            db 69, 131, 67, 27, 131, 71, 17, 135, 79, 28, 137, 67, 0, 28, 160, 67, 3, 148, 79, 133, 71, 30, 130, 67
            db 129, 69, 133, 72, 129, 15, 194, 73, 129, 15, 2, 131, 72, 129, 69, 130, 67, 30, 133, 71, 17, 131, 79, 34
            db 131, 67, 0, 79, 137, 71, 28, 130, 67, 129, 69, 133, 72, 129, 15, 198, 73, 129, 15, 3, 130, 72, 129, 69
            db 130, 67, 33, 132, 71, 0, 59, 129, 79, 14, 142, 71, 26, 130, 67, 129, 69, 133, 72, 129, 15, 202, 73, 129
            db 15, 3, 130, 72, 129, 69, 130, 67, 35, 133, 71, 14, 129, 79, 0, 54, 134, 79, 9, 147, 71, 23, 131, 67
            db 129, 69, 133, 72, 129, 15, 206, 73, 129, 15, 3, 130, 72, 129, 69, 131, 67, 37, 133, 71, 10, 133, 79, 0
            db 22, 129, 79, 27, 138, 79, 5, 151, 71, 22, 129, 67, 129, 69, 134, 72, 129, 15, 210, 73, 129, 15, 3, 131
            db 72, 129, 69, 129, 67, 41, 132, 71, 11, 132, 79, 27, 129, 79, 0, 15, 136, 79, 22, 143, 79, 3, 153, 71
            db 19, 130, 64, 129, 69, 134, 72, 129, 15, 214, 73, 129, 15, 4, 130, 72, 129, 69, 130, 64, 42, 130, 71, 13
            db 133, 79, 23, 135, 79, 0, 8, 143, 79, 18, 147, 79, 44, 131, 64, 129, 69, 134, 72, 129, 15, 218, 73, 129
            db 15, 4, 130, 72, 129, 69, 131, 64, 59, 132, 79, 26, 135, 79, 0, 1, 150, 79, 13, 148, 79, 132, 71, 42
            db 130, 64, 130, 69, 134, 72, 129, 15, 222, 73, 129, 15, 4, 130, 72, 130, 69, 130, 64, 42, 132, 71, 15, 133
            db 79, 28, 135, 79, 0, 151, 79, 8, 149, 79, 136, 71, 40, 130, 64, 129, 69, 135, 72, 129, 15, 226, 73, 129
            db 15, 4, 131, 72, 129, 69, 130, 64, 44, 132, 71, 16, 133, 79, 30, 129, 79, 0, 27, 149, 79, 140, 71, 37
            db 131, 64, 129, 69, 135, 72, 129, 15, 230, 73, 129, 15, 5, 130, 72, 129, 69, 131, 64, 45, 132, 71, 17, 132
            db 79, 0, 26, 146, 79, 144, 71, 35, 130, 64, 130, 69, 135, 72, 129, 15, 234, 73, 129, 15, 5, 130, 72, 130
            db 69, 130, 64, 47, 132, 71, 17, 129, 79, 0, 18, 133, 71, 16, 149, 71, 33, 130, 64, 130, 69, 135, 72, 129
            db 15, 238, 73, 129, 15, 5, 130, 72, 130, 69, 130, 64, 49, 133, 71, 16, 133, 71, 0, 13, 138, 71, 12, 153
            db 71, 30, 131, 64, 129, 69, 136, 72, 129, 15, 242, 73, 129, 15, 5, 131, 72, 129, 69, 131, 64, 51, 132, 71
            db 17, 133, 71, 0, 9, 142, 71, 8, 157, 71, 26, 130, 65, 2, 130, 69, 136, 72, 129, 15, 246, 73, 129, 15
            db 6, 130, 72, 130, 69, 2, 130, 65, 51, 132, 71, 18, 132, 71, 0, 4, 147, 71, 4, 161, 71, 23, 133, 65
            db 130, 69, 136, 72, 129, 15, 250, 73, 129, 15, 6, 130, 72, 130, 69, 2, 131, 65, 52, 132, 71, 18, 133, 71
            db 0, 151, 71, 3, 162, 71, 21, 133, 65, 130, 69, 134, 72, 129, 75, 1, 129, 15, 254, 73, 129, 15, 1, 129
            db 75, 4, 130, 72, 130, 69, 3, 130, 65, 54, 129, 71, 22, 132, 71, 0, 79, 132, 65, 130, 69, 135, 72, 129
            db 75, 1, 129, 15, 255, 73, 1, 130, 73, 129, 15, 1, 129, 75, 4, 131, 72, 130, 69, 2, 130, 65, 0, 76
            db 133, 65, 130, 69, 135, 72, 129, 75, 1, 129, 15, 255, 73, 5, 130, 73, 129, 15, 1, 129, 75, 5, 130, 72
            db 130, 69, 2, 131, 65, 0, 74, 133, 65, 130, 69, 135, 72, 129, 75, 1, 129, 15, 255, 73, 9, 130, 73, 129
            db 15, 1, 129, 75, 5, 130, 72, 130, 69, 3, 130, 65, 0, 72, 132, 65, 131, 69, 135, 72, 129, 75, 1, 129
            db 15, 255, 73, 13, 130, 73, 129, 15, 1, 129, 75, 5, 130, 72, 131, 69, 2, 130, 65, 0, 69, 133, 65, 130
            db 69, 136, 72, 129, 75, 1, 129, 15, 255, 74, 147, 74, 129, 15, 1, 129, 75, 5, 131, 72, 130, 69, 2, 131
            db 65, 0, 67, 133, 65, 130, 69, 136, 72, 129, 75, 1, 129, 15, 255, 74, 21, 130, 74, 129, 15, 1, 129, 75
            db 6, 130, 72, 130, 69, 3, 130, 65, 0, 65, 132, 65, 131, 69, 136, 72, 129, 75, 1, 129, 15, 255, 74, 25
            db 130, 74, 129, 15, 1, 129, 75, 6, 130, 72, 131, 69, 2, 130, 65, 0, 63, 132, 65, 131, 69, 136, 72, 129
            db 75, 1, 129, 15, 255, 74, 29, 130, 74, 129, 15, 1, 129, 75, 6, 130, 72, 1, 130, 69, 2, 130, 65, 0
            db 65, 130, 69, 137, 72, 129, 75, 1, 129, 15, 255, 74, 33, 130, 74, 129, 15, 1, 129, 75, 6, 131, 72, 130
            db 69, 0, 58, 130, 67, 3, 130, 69, 137, 72, 129, 75, 1, 129, 15, 255, 74, 37, 130, 74, 129, 15, 1, 129
            db 75, 7, 130, 72, 130, 69, 3, 130, 67, 0, 55, 133, 67, 131, 69, 137, 72, 129, 75, 1, 129, 15, 255, 74
            db 41, 130, 74, 129, 15, 1, 129, 75, 7, 130, 72, 131, 69, 2, 131, 67, 0, 53, 133, 67, 131, 69, 137, 72
            db 129, 75, 1, 129, 15, 255, 74, 45, 130, 74, 129, 15, 1, 129, 75, 7, 130, 72, 1, 130, 69, 3, 130, 67
            db 0, 50, 133, 67, 131, 69, 138, 72, 129, 75, 1, 129, 15, 255, 74, 49, 130, 74, 129, 15, 1, 129, 75, 7
            db 131, 72, 131, 69, 2, 131, 67, 0, 48, 133, 67, 131, 69, 138, 72, 129, 75, 1, 129, 15, 255, 74, 53, 130
            db 74, 129, 15, 1, 129, 75, 8, 130, 72, 1, 130, 69, 3, 130, 67, 0, 45, 134, 67, 131, 69, 138, 72, 129
            db 75, 1, 129, 15, 255, 74, 57, 130, 74, 129, 15, 1, 129, 75, 8, 130, 72, 1, 130, 69, 3, 131, 67, 0
            db 43, 133, 67, 132, 69, 138, 72, 129, 75, 1, 129, 15, 255, 74, 61, 130, 74, 129, 15, 1, 129, 75, 8, 130
            db 72, 1, 131, 69, 3, 130, 67, 0, 40, 134, 67, 131, 69, 139, 72, 129, 75, 1, 129, 15, 255, 74, 65, 130
            db 74, 129, 15, 1, 129, 75, 8, 131, 72, 1, 130, 69, 3, 131, 67, 0, 38, 134, 67, 131, 69, 139, 72, 129
            db 75, 1, 129, 15, 255, 74, 69, 130, 74, 129, 15, 1, 129, 75, 9, 130, 72, 1, 130, 69, 4, 130, 67, 0
            db 35, 134, 67, 132, 69, 139, 72, 129, 75, 1, 129, 15, 255, 74, 73, 130, 74, 129, 15, 1, 129, 75, 9, 130
            db 72, 1, 131, 69, 3, 131, 67, 0, 33, 134, 67, 132, 69, 139, 72, 129, 75, 1, 129, 15, 255, 74, 77, 130
            db 74, 129, 15, 1, 129, 75, 9, 130, 72, 2, 130, 69, 4, 130, 67, 0, 30, 135, 67, 131, 69, 140, 72, 129
            db 75, 1, 129, 15, 255, 74, 81, 130, 74, 129, 15, 1, 129, 75, 9, 131, 72, 1, 130, 69, 4, 131, 67, 0
            db 28, 135, 67, 131, 69, 140, 72, 129, 75, 1, 129, 15, 255, 74, 85, 130, 74, 129, 15, 1, 129, 75, 10, 130
            db 72, 1, 130, 69, 5, 130, 67, 0, 26, 134, 67, 132, 69, 140, 72, 129, 75, 1, 129, 15, 255, 74, 89, 130
            db 74, 129, 15, 1, 129, 75, 10, 130, 72, 1, 131, 69, 4, 130, 67, 0, 30, 132, 69, 140, 72, 129, 75, 1
            db 129, 15, 255, 74, 93, 130, 74, 129, 15, 1, 129, 75, 10, 130, 72, 2, 130, 69, 0, 21, 130, 65, 5, 131
            db 69, 141, 72, 129, 75, 1, 129, 15, 255, 74, 97, 130, 74, 129, 15, 1, 129, 75, 10, 131, 72, 1, 130, 69
            db 5, 130, 65, 0, 18, 133, 65, 3, 131, 69, 141, 72, 129, 75, 1, 129, 15, 255, 74, 101, 130, 74, 129, 15
            db 1, 129, 75, 11, 130, 72, 1, 130, 69, 5, 131, 65, 0, 16, 135, 65, 132, 69, 141, 72, 129, 75, 1, 129
            db 15, 255, 74, 105, 130, 74, 129, 15, 1, 129, 75, 11, 130, 72, 1, 131, 69, 5, 130, 65, 0, 13, 136, 65
            db 132, 69, 141, 72, 129, 75, 1, 129, 15, 255, 74, 109, 130, 74, 129, 15, 1, 129, 75, 11, 130, 72, 2, 130
            db 69, 5, 131, 65, 0, 11, 135, 65, 132, 69, 142, 72, 129, 75, 1, 129, 15, 255, 74, 113, 130, 74, 129, 15
            db 1, 129, 75, 11, 131, 72, 1, 131, 69, 5, 130, 65, 0, 9, 135, 65, 132, 69, 142, 72, 129, 75, 1, 129
            db 15, 255, 74, 117, 130, 74, 129, 15, 1, 129, 75, 12, 130, 72, 2, 130, 69, 5, 130, 65, 0, 6, 136, 65
            db 132, 69, 142, 72, 129, 75, 1, 129, 15, 255, 74, 121, 130, 74, 129, 15, 1, 129, 75, 12, 130, 72, 2, 130
            db 69, 5, 131, 65, 0, 4, 136, 65, 132, 69, 142, 72, 129, 75, 1, 129, 15, 255, 74, 125, 130, 74, 129, 15
            db 1, 129, 75, 12, 130, 72, 2, 130, 69, 6, 130, 65, 0, 1, 136, 65, 132, 69, 143, 72, 129, 75, 1, 129
            db 15, 255, 74, 127, 2, 130, 74, 129, 15, 1, 129, 75, 12, 131, 72, 1, 131, 69, 5, 131, 65, 0, 135, 65
            db 132, 69, 143, 72, 129, 75, 1, 129, 15, 255, 74, 127, 6, 130, 74, 129, 15, 1, 129, 75, 13, 130, 72, 2
            db 130, 69, 6, 129, 65, 0, 5, 132, 69, 143, 72, 129, 75, 1, 129, 15, 255, 74, 127, 10, 130, 74, 129, 15
            db 1, 129, 75, 13, 130, 72, 2, 130, 69, 0, 2, 133, 69, 143, 72, 129, 75, 1, 129, 15, 255, 74, 127, 14
            db 130, 74, 129, 15, 1, 129, 75, 13, 130, 72, 2, 131, 69, 0, 132, 69, 144, 72, 129, 75, 1, 129, 15, 255
            db 74, 127, 18, 130, 74, 129, 15, 1, 129, 75, 13, 131, 72, 2, 130, 69, 0, 2, 144, 72, 129, 75, 1, 129
            db 15, 255, 74, 127, 22, 130, 74, 129, 15, 1, 129, 75, 14, 130, 72, 0, 144, 72, 129, 75, 1, 129, 15, 255
            db 74, 127, 26, 130, 74, 129, 15, 1, 129, 75, 14, 130, 72, 0, 14, 129, 75, 1, 129, 15, 255, 74, 127, 30
            db 130, 74, 129, 15, 1, 129, 75, 0, 12, 129, 75, 1, 129, 15, 255, 74, 127, 34, 130, 74, 129, 15, 1, 129
            db 75, 0, 10, 129, 75, 1, 129, 15, 255, 74, 127, 38, 130, 74, 129, 15, 1, 129, 75, 0, 8, 129, 75, 1
            db 129, 15, 255, 74, 127, 42, 130, 74, 129, 15, 1, 129, 75, 0, 6, 129, 75, 1, 129, 15, 255, 74, 127, 46
            db 130, 74, 129, 15, 1, 129, 75, 0, 4, 129, 75, 1, 129, 15, 255, 74, 127, 50, 130, 74, 129, 15, 1, 129
            db 75, 0, 2, 129, 75, 1, 129, 15, 255, 74, 127, 54, 130, 74, 129, 15, 1, 129, 75, 0, 129, 75, 1, 129
            db 15, 255, 74, 127, 58, 130, 74, 129, 15, 1, 129, 75, 0, 129, 15, 255, 74, 127, 62, 130, 74, 129, 15, 0
            db 255, 74, 127, 65, 129, 74, 0, 127, 127, 0, 127, 127, 0, 127, 127, 0, 127, 127, 0
city_left_data:
            db 129, 66, 145, 67, 139, 66, 134, 67, 139, 70, 133, 67, 130, 76, 156, 64, 129, 76, 133, 65, 131, 66, 131, 65
            db 134, 66, 130, 65, 130, 76, 132, 66, 131, 67, 129, 66, 134, 67, 130, 76, 131, 65, 131, 75, 255, 80, 165, 80
            db 137, 75, 143, 65, 132, 76, 131, 67, 0, 56, 129, 66, 30, 129, 65, 23, 129, 66, 127, 48, 137, 75, 145, 65
            db 0, 57, 129, 66, 30, 129, 65, 36, 129, 75, 127, 33, 136, 75, 147, 65, 0, 58, 129, 66, 30, 132, 65, 19
            db 129, 66, 9, 129, 65, 127, 34, 137, 75, 148, 65, 0, 59, 129, 66, 127, 95, 137, 75, 150, 65, 0, 60, 130
            db 66, 51, 129, 66, 4, 129, 70, 4, 129, 65, 2, 129, 75, 127, 27, 136, 75, 148, 65, 129, 70, 0, 62, 129
            db 66, 56, 129, 70, 127, 32, 137, 75, 147, 65, 131, 70, 0, 63, 129, 66, 50, 129, 66, 9, 129, 65, 2, 129
            db 75, 127, 23, 136, 75, 147, 65, 133, 70, 0, 93, 129, 65, 9, 129, 67, 16, 129, 70, 127, 28, 136, 75, 146
            db 65, 136, 70, 0, 94, 129, 65, 30, 129, 65, 2, 129, 75, 127, 19, 135, 75, 146, 65, 138, 70, 0, 95, 129
            db 65, 8, 129, 67, 16, 129, 70, 127, 24, 136, 75, 145, 65, 140, 70, 0, 126, 129, 65, 2, 255, 81, 145, 81
            db 6, 147, 65, 0, 68, 129, 66, 27, 129, 65, 8, 129, 67, 127, 44, 149, 65, 0, 69, 130, 66, 26, 129, 65
            db 8, 132, 67, 17, 129, 65, 127, 21, 150, 65, 0, 71, 129, 66, 26, 131, 65, 127, 46, 152, 65, 0, 72, 130
            db 66, 10, 129, 70, 38, 129, 66, 4, 129, 65, 127, 15, 129, 75, 129, 76, 145, 65, 129, 66, 0, 74, 129, 66
            db 10, 129, 70, 38, 129, 66, 4, 129, 76, 127, 13, 131, 76, 15, 131, 66, 0, 18, 131, 67, 54, 130, 66, 9
            db 129, 70, 23, 129, 67, 127, 30, 130, 75, 16, 133, 66, 0, 151, 67, 64, 129, 70, 15, 129, 70, 21, 129, 66
            db 4, 129, 75, 127, 8, 132, 75, 13, 136, 66, 0, 23, 131, 67, 62, 129, 70, 15, 129, 70, 6, 129, 67, 127
            db 26, 133, 75, 11, 138, 66, 0, 26, 130, 67, 61, 129, 70, 22, 129, 67, 5, 129, 76, 7, 129, 66, 4, 129
            db 75, 127, 4, 135, 75, 9, 140, 66, 17, 133, 65, 0, 28, 135, 67, 70, 129, 70, 127, 28, 135, 75, 130, 64
            db 36, 135, 65, 0, 113, 129, 67, 5, 129, 65, 12, 129, 75, 255, 82, 135, 75, 131, 64, 33, 138, 65, 0, 93
            db 129, 66, 12, 129, 70, 7, 131, 67, 13, 129, 64, 127, 135, 75, 133, 64, 31, 140, 65, 0, 94, 129, 66, 25
            db 129, 65, 127, 9, 134, 75, 135, 64, 29, 142, 65, 0, 35, 130, 67, 58, 129, 66, 25, 130, 65, 8, 129, 64
            db 1, 129, 75, 121, 134, 75, 137, 64, 28, 143, 65, 0, 37, 130, 67, 57, 129, 66, 13, 129, 66, 127, 15, 134
            db 75, 139, 64, 0, 39, 130, 67, 56, 129, 66, 13, 129, 66, 20, 129, 64, 1, 129, 75, 117, 133, 75, 141, 64
            db 0, 41, 130, 67, 55, 129, 66, 13, 129, 66, 5, 129, 66, 4, 129, 65, 126, 134, 75, 142, 64, 19, 148, 65
            db 129, 66, 0, 43, 130, 67, 74, 129, 66, 13, 129, 64, 1, 129, 75, 112, 134, 75, 144, 64, 17, 147, 65, 132
            db 66, 0, 45, 134, 67, 62, 129, 66, 10, 129, 65, 4, 129, 66, 117, 133, 75, 144, 64, 129, 66, 15, 148, 65
            db 134, 66, 0, 114, 129, 66, 5, 129, 66, 13, 129, 64, 1, 129, 75, 108, 133, 75, 144, 64, 131, 66, 13, 147
            db 65, 137, 66, 0, 121, 129, 66, 3, 129, 65, 4, 129, 66, 112, 133, 75, 144, 64, 133, 66, 11, 146, 65, 140
            db 66, 0, 126, 131, 65, 6, 129, 64, 1, 129, 75, 232, 83, 132, 75, 144, 64, 135, 66, 10, 147, 65, 0, 127
            db 4, 129, 66, 108, 133, 75, 143, 64, 137, 66, 0, 123, 129, 66, 12, 129, 64, 106, 145, 64, 30, 129, 66, 0
            db 124, 129, 66, 116, 147, 64, 27, 132, 66, 0, 127, 6, 129, 66, 3, 129, 64, 102, 140, 64, 129, 66, 32, 134
            db 66, 0, 103, 129, 67, 21, 129, 66, 124, 131, 66, 29, 137, 66, 0, 104, 129, 67, 21, 129, 66, 7, 129, 66
            db 113, 133, 66, 26, 140, 66, 0, 105, 129, 67, 127, 13, 135, 66, 0, 56, 130, 64, 48, 132, 67, 19, 129, 76
            db 5, 129, 66, 108, 137, 66, 13, 132, 64, 0, 58, 131, 64, 77, 129, 75, 99, 129, 75, 129, 76, 24, 134, 64
            db 0, 61, 130, 64, 67, 129, 64, 105, 130, 75, 130, 76, 21, 137, 64, 0, 63, 133, 64, 42, 129, 67, 7, 129
            db 76, 12, 130, 64, 6, 129, 75, 222, 84, 132, 75, 22, 138, 64, 36, 135, 65, 0, 111, 130, 67, 6, 129, 65
            db 112, 134, 75, 65, 138, 65, 0, 68, 131, 64, 13, 131, 65, 26, 129, 67, 6, 129, 65, 8, 129, 66, 10, 129
            db 75, 89, 135, 75, 129, 67, 30, 129, 66, 30, 142, 65, 0, 71, 130, 64, 14, 130, 65, 25, 131, 67, 4, 130
            db 65, 7, 129, 66, 2, 129, 64, 4, 129, 67, 89, 135, 75, 131, 67, 12, 143, 64, 132, 66, 29, 143, 65, 0
            db 73, 131, 64, 13, 132, 65, 10, 129, 66, 37, 129, 75, 85, 134, 75, 133, 67, 10, 143, 64, 134, 66, 0, 76
            db 133, 64, 23, 129, 66, 18, 129, 65, 7, 129, 66, 2, 129, 64, 4, 129, 67, 85, 134, 75, 135, 67, 7, 143
            db 64, 137, 66, 18, 154, 65, 0, 18, 129, 66, 74, 130, 65, 10, 129, 66, 18, 129, 65, 10, 131, 64, 2, 129
            db 67, 1, 129, 75, 1, 129, 76, 70, 129, 76, 7, 133, 75, 138, 67, 6, 144, 64, 24, 157, 65, 0, 19, 133
            db 66, 71, 129, 65, 10, 129, 66, 18, 129, 65, 7, 129, 66, 79, 131, 76, 5, 133, 75, 138, 67, 129, 66, 15
            db 129, 66, 27, 161, 65, 0, 24, 133, 66, 67, 130, 65, 20, 129, 66, 7, 131, 65, 5, 129, 66, 3, 129, 66
            db 2, 129, 67, 1, 129, 75, 1, 129, 75, 65, 130, 75, 6, 133, 75, 138, 67, 131, 66, 12, 132, 66, 26, 158
            db 65, 129, 66, 0, 98, 131, 65, 9, 129, 66, 8, 129, 66, 90, 130, 75, 129, 65, 4, 133, 75, 138, 67, 133
            db 66, 10, 134, 66, 51, 134, 66, 0, 35, 129, 66, 75, 130, 66, 7, 130, 66, 13, 129, 66, 3, 129, 66, 2
            db 129, 67, 1, 131, 75, 61, 131, 75, 130, 65, 2, 133, 75, 138, 67, 135, 66, 7, 137, 66, 45, 140, 66, 0
            db 129, 70, 35, 133, 66, 72, 130, 66, 30, 129, 65, 1, 187, 85, 131, 75, 132, 65, 5, 140, 67, 0, 41, 133
            db 66, 77, 129, 66, 17, 129, 66, 1, 129, 67, 60, 131, 75, 134, 65, 3, 136, 67, 129, 66, 65, 129, 66, 0
            db 124, 129, 66, 4, 129, 76, 12, 129, 66, 1, 129, 67, 2, 129, 75, 54, 131, 75, 134, 65, 129, 66, 3, 134
            db 67, 132, 66, 40, 133, 64, 15, 134, 66, 0, 125, 130, 66, 3, 129, 64, 12, 129, 66, 1, 129, 66, 129, 65
            db 54, 130, 75, 134, 65, 131, 66, 6, 135, 66, 9, 132, 67, 23, 137, 64, 9, 140, 66, 0, 127, 4, 130, 64
            db 5, 129, 67, 7, 129, 66, 1, 129, 75, 50, 131, 75, 133, 65, 133, 66, 19, 135, 67, 22, 138, 64, 0, 127
            db 12, 130, 67, 6, 129, 65, 49, 131, 75, 135, 65, 23, 136, 67, 0, 127, 6, 130, 64, 63, 133, 65, 129, 66
            db 32, 129, 66, 8, 153, 64, 0, 127, 2, 129, 66, 5, 131, 64, 129, 66, 2, 129, 67, 5, 129, 66, 129, 65
            db 48, 132, 65, 131, 66, 18, 139, 67, 132, 66, 7, 152, 64, 129, 66, 0, 84, 129, 66, 45, 129, 66, 8, 129
            db 66, 2, 129, 67, 2, 129, 65, 2, 129, 66, 50, 133, 66, 4, 133, 65, 6, 139, 67, 135, 66, 27, 133, 66
            db 0, 56, 129, 70, 28, 133, 66, 41, 129, 66, 9, 129, 66, 1, 130, 67, 62, 134, 65, 5, 134, 67, 129, 66
            db 35, 137, 66, 0, 57, 135, 70, 69, 129, 66, 8, 129, 66, 68, 129, 66, 9, 132, 66, 27, 129, 66, 0, 68
            db 129, 66, 24, 129, 66, 40, 130, 66, 7, 129, 66, 1, 132, 66, 176, 86, 5, 133, 65, 133, 66, 6, 135, 66
            db 19, 137, 66, 0, 69, 136, 66, 17, 133, 66, 19, 129, 76, 129, 65, 27, 129, 65, 52, 131, 65, 129, 66, 100
            db 137, 65, 0, 103, 131, 67, 14, 129, 65, 26, 129, 66, 129, 65, 46, 130, 76, 2, 130, 65, 131, 66, 95, 142
            db 65, 0, 106, 132, 67, 11, 132, 65, 13, 129, 67, 9, 129, 66, 129, 75, 44, 129, 75, 4, 133, 66, 27, 135
            db 67, 47, 156, 65, 0, 110, 132, 67, 11, 129, 65, 13, 130, 67, 4, 129, 65, 3, 129, 67, 129, 75, 40, 129
            db 75, 131, 67, 13, 133, 65, 17, 136, 67, 42, 161, 65, 0, 114, 131, 67, 9, 131, 65, 12, 130, 67, 6, 129
            db 66, 129, 67, 129, 75, 36, 129, 75, 133, 67, 129, 66, 12, 134, 65, 6, 147, 67, 41, 162, 65, 0, 127, 11
            db 130, 66, 3, 130, 67, 1, 130, 65, 2, 129, 66, 129, 67, 129, 75, 32, 129, 75, 133, 67, 132, 66, 5, 139
            db 65, 129, 66, 6, 140, 67, 135, 66, 0, 127, 2, 129, 76, 129, 64, 10, 129, 66, 3, 130, 66, 1, 129, 65
            db 2, 129, 66, 129, 67, 129, 75, 28, 131, 75, 131, 67, 129, 66, 10, 136, 65, 133, 66, 12, 129, 66, 36, 137
            db 64, 0, 127, 4, 130, 64, 9, 130, 66, 9, 129, 67, 5, 142, 78, 9, 130, 67, 133, 66, 14, 129, 66, 14
            db 135, 66, 35, 138, 64, 0, 127, 6, 133, 64, 9, 131, 66, 129, 67, 40, 131, 67, 5, 133, 66, 40, 154, 64
            db 0, 118, 132, 66, 1, 129, 66, 26, 130, 66, 33, 131, 67, 3, 132, 66, 95, 129, 66, 7, 140, 66, 0, 124
            db 131, 66, 27, 133, 87, 14, 137, 87, 3, 132, 66, 90, 140, 66, 0, 127, 18, 129, 65, 3, 129, 67, 42, 131
            db 67, 12, 134, 65, 0, 103, 132, 66, 3, 133, 66, 14, 131, 66, 1, 131, 66, 2, 133, 67, 3, 131, 65, 131
            db 66, 33, 131, 67, 4, 131, 66, 4, 142, 65, 6, 147, 67, 6, 137, 66, 7, 137, 66, 0, 127, 16, 130, 67
            db 135, 66, 33, 132, 66, 10, 133, 66, 3, 133, 66, 6, 148, 67, 0, 127, 127, 0, 127, 11, 130, 66, 1, 131
            db 66, 5, 130, 67, 129, 70, 32, 133, 70, 2, 132, 67, 23, 135, 66, 5, 135, 66, 0, 127, 22, 130, 66, 40
            db 132, 66, 0, 127, 26, 129, 79, 28, 129, 79, 127, 0, 127, 20, 129, 65, 129, 79, 2, 131, 79, 29, 133, 79
            db 131, 67, 6, 129, 79, 1, 136, 65, 0, 127, 18, 130, 65, 130, 79, 129, 67, 129, 79, 131, 71, 130, 72, 129
            db 15, 146, 73, 129, 15, 130, 72, 132, 69, 136, 71, 131, 79, 130, 67, 3, 134, 79, 3, 134, 65, 0, 127, 15
            db 131, 67, 131, 79, 129, 71, 129, 79, 132, 71, 21, 132, 73, 129, 15, 130, 72, 8, 131, 71, 130, 79, 2, 134
            db 71, 1, 134, 79, 8, 134, 67, 0, 127, 7, 132, 64, 3, 131, 67, 130, 79, 135, 71, 130, 72, 129, 15, 154
            db 73, 129, 15, 130, 72, 129, 69, 7, 130, 71, 8, 134, 71, 1, 131, 79, 2, 129, 79, 8, 134, 67, 14, 136
            db 64, 0, 124, 133, 65, 1, 136, 64, 132, 67, 131, 79, 134, 71, 129, 69, 130, 72, 129, 15, 158, 73, 129, 15
            db 130, 72, 130, 69, 19, 132, 71, 3, 134, 79, 8, 136, 67, 14, 144, 64, 11, 139, 65, 0, 123, 134, 65, 129
            db 76, 11, 132, 79, 5, 129, 69, 131, 72, 31, 132, 73, 129, 15, 131, 72, 29, 134, 79, 40, 130, 64, 20, 136
            db 65, 0, 118, 129, 76, 138, 65, 8, 129, 79, 1, 132, 79, 134, 71, 129, 69, 131, 72, 129, 15, 166, 73, 129
            db 15, 130, 72, 20, 134, 71, 7, 135, 79, 5, 129, 79, 57, 143, 65, 0, 93, 136, 65, 33, 135, 79, 135, 71
            db 129, 69, 131, 72, 129, 15, 170, 73, 129, 15, 131, 72, 130, 69, 129, 65, 19, 135, 71, 7, 131, 79, 3, 139
            db 79, 0, 85, 144, 65, 30, 137, 79, 135, 71, 130, 69, 46, 132, 73, 129, 15, 131, 72, 129, 69, 130, 65, 22
            db 134, 71, 18, 139, 79, 0, 84, 145, 65, 27, 129, 79, 1, 134, 79, 138, 71, 129, 65, 132, 72, 129, 15, 178
            db 73, 129, 15, 132, 72, 129, 69, 131, 65, 23, 132, 71, 2, 136, 71, 15, 135, 79, 3, 129, 79, 0, 111, 134
            db 67, 8, 132, 79, 4, 140, 71, 129, 65, 132, 72, 129, 15, 182, 73, 129, 15, 1, 131, 72, 129, 69, 130, 65
            db 35, 137, 71, 17, 139, 79, 0, 110, 135, 67, 5, 135, 79, 2, 141, 71, 129, 67, 129, 69, 59, 132, 73, 129
            db 15, 131, 72, 2, 132, 67, 38, 136, 71, 20, 139, 79, 0, 104, 141, 67, 2, 138, 79, 1, 141, 71, 129, 67
            db 129, 69, 132, 72, 129, 15, 190, 73, 129, 15, 132, 72, 130, 69, 131, 67, 43, 133, 71, 26, 139, 79, 0, 103
            db 142, 67, 10, 130, 71, 13, 129, 67, 133, 72, 129, 15, 194, 73, 129, 15, 1, 132, 72, 129, 69, 132, 67, 47
            db 135, 71, 27, 134, 79, 0, 69, 140, 64, 44, 132, 71, 12, 129, 67, 129, 69, 72, 132, 73, 129, 15, 1, 132
            db 72, 129, 69, 131, 67, 51, 136, 71, 0, 68, 141, 64, 35, 129, 79, 6, 134, 71, 11, 129, 67, 129, 69, 133
            db 72, 129, 15, 202, 73, 129, 15, 2, 131, 72, 129, 69, 132, 67, 55, 135, 71, 22, 129, 79, 0, 41, 138, 67
            db 63, 131, 79, 4, 136, 71, 10, 129, 67, 129, 69, 133, 72, 129, 15, 206, 73, 129, 15, 2, 131, 72, 130, 69
            db 131, 67, 59, 135, 71, 16, 130, 79, 0, 36, 143, 67, 6, 152, 64, 19, 129, 79, 11, 133, 79, 2, 138, 71
            db 9, 129, 67, 129, 69, 134, 72, 79, 132, 73, 129, 15, 1, 133, 72, 130, 67, 64, 136, 71, 0, 35, 144, 67
            db 5, 153, 64, 16, 132, 79, 9, 135, 79, 20, 129, 64, 129, 69, 134, 72, 129, 15, 214, 73, 129, 15, 3, 131
            db 72, 129, 69, 132, 64, 66, 131, 71, 0, 24, 155, 67, 43, 135, 79, 7, 137, 79, 19, 129, 64, 129, 69, 134
            db 72, 129, 15, 218, 73, 129, 15, 3, 131, 72, 130, 69, 131, 64, 0, 19, 160, 67, 40, 138, 79, 5, 137, 79
            db 130, 71, 18, 129, 64, 130, 69, 97, 132, 73, 129, 15, 2, 132, 72, 129, 69, 132, 64, 66, 131, 71, 0, 18
            db 161, 67, 38, 140, 79, 3, 137, 79, 132, 71, 17, 129, 64, 129, 69, 135, 72, 129, 15, 226, 73, 129, 15, 3
            db 132, 72, 129, 69, 132, 64, 0, 86, 143, 79, 2, 137, 79, 133, 71, 16, 129, 64, 129, 69, 135, 72, 129, 15
            db 230, 73, 129, 15, 4, 131, 72, 130, 69, 131, 64, 0, 83, 146, 79, 9, 135, 71, 15, 129, 64, 130, 69, 110
            db 132, 73, 129, 15, 3, 132, 72, 129, 69, 132, 64, 0, 82, 145, 79, 130, 71, 7, 137, 71, 14, 129, 64, 130
            db 69, 135, 72, 129, 15, 238, 73, 129, 15, 4, 131, 72, 130, 69, 132, 64, 0, 97, 132, 71, 5, 139, 71, 13
            db 129, 64, 129, 69, 136, 72, 129, 15, 242, 73, 129, 15, 4, 132, 72, 130, 69, 131, 64, 0, 95, 134, 71, 4
            db 140, 71, 11, 129, 65, 1, 130, 69, 123, 132, 73, 129, 15, 4, 132, 72, 129, 69, 129, 64, 3, 132, 65, 0
            db 80, 129, 79, 12, 136, 71, 2, 142, 71, 10, 130, 65, 130, 69, 136, 72, 129, 15, 250, 73, 129, 15, 5, 131
            db 72, 130, 69, 4, 131, 65, 0, 78, 131, 79, 10, 138, 71, 25, 130, 65, 130, 69, 134, 72, 129, 75, 1, 129
            db 15, 254, 73, 129, 15, 1, 129, 75, 3, 131, 72, 131, 69, 3, 132, 65, 0, 75, 134, 79, 8, 140, 71, 24
            db 130, 65, 130, 69, 135, 72, 127, 2, 132, 73, 129, 15, 1, 129, 75, 2, 133, 72, 129, 69, 4, 132, 65, 0
            db 179, 67, 22, 136, 79, 6, 142, 71, 23, 130, 65, 130, 69, 135, 72, 129, 75, 129, 72, 129, 15, 255, 73, 4
            db 131, 73, 129, 15, 1, 129, 75, 4, 131, 72, 130, 69, 4, 131, 65, 0, 70, 139, 79, 4, 144, 71, 22, 130
            db 65, 130, 69, 135, 72, 129, 75, 129, 72, 129, 15, 255, 73, 8, 131, 73, 129, 15, 1, 129, 75, 4, 131, 72
            db 131, 69, 3, 132, 65, 0, 68, 141, 79, 2, 146, 71, 21, 130, 65, 131, 69, 127, 21, 132, 73, 129, 15, 1
            db 129, 75, 3, 132, 72, 130, 69, 4, 132, 65, 0, 65, 144, 79, 1, 147, 71, 20, 130, 65, 130, 69, 136, 72
            db 129, 75, 129, 72, 129, 15, 255, 74, 147, 74, 129, 15, 1, 129, 75, 4, 132, 72, 130, 69, 4, 131, 65, 0
            db 63, 146, 79, 39, 130, 65, 130, 69, 136, 72, 129, 75, 129, 72, 129, 15, 255, 74, 20, 131, 74, 129, 15, 1
            db 129, 75, 5, 131, 72, 131, 69, 3, 132, 65, 0, 60, 149, 79, 38, 130, 65, 131, 69, 127, 34, 132, 74, 129
            db 15, 1, 129, 75, 4, 132, 72, 130, 69, 4, 132, 65, 0, 50, 129, 79, 7, 149, 79, 130, 71, 39, 131, 69
            db 136, 72, 129, 75, 129, 72, 129, 15, 255, 74, 28, 131, 74, 129, 15, 1, 129, 75, 5, 131, 72, 131, 69, 4
            db 131, 65, 0, 47, 132, 79, 4, 150, 79, 132, 71, 38, 130, 69, 137, 72, 129, 75, 129, 72, 129, 15, 255, 74
            db 32, 131, 74, 129, 15, 1, 129, 75, 5, 132, 72, 131, 69, 0, 45, 134, 79, 2, 150, 79, 134, 71, 35, 129
            db 67, 127, 51, 132, 74, 129, 15, 1, 129, 75, 5, 132, 72, 130, 69, 4, 131, 67, 0, 42, 137, 79, 22, 136
            db 71, 34, 130, 67, 131, 69, 137, 72, 129, 75, 129, 72, 129, 15, 255, 74, 40, 131, 74, 129, 15, 1, 129, 75
            db 6, 131, 72, 131, 69, 0, 39, 140, 79, 20, 138, 71, 33, 130, 67, 131, 69, 137, 72, 129, 75, 129, 72, 129
            db 15, 255, 74, 44, 131, 74, 129, 15, 1, 129, 75, 6, 131, 72, 131, 69, 0, 36, 143, 79, 18, 140, 71, 32
            db 130, 67, 131, 69, 138, 72, 127, 50, 132, 74, 129, 15, 1, 129, 75, 5, 131, 72, 0, 34, 145, 79, 16, 142
            db 71, 31, 130, 67, 131, 69, 138, 72, 129, 75, 129, 72, 129, 15, 255, 74, 52, 131, 74, 129, 15, 1, 129, 75
            db 0, 31, 148, 79, 14, 144, 71, 30, 130, 67, 131, 69, 138, 72, 129, 75, 129, 72, 129, 15, 255, 74, 56, 131
            db 74, 129, 15, 1, 129, 75, 0, 28, 151, 79, 12, 146, 71, 29, 130, 67, 132, 69, 127, 72, 132, 74, 129, 15
            db 0, 26, 153, 79, 10, 148, 71, 27, 131, 67, 131, 69, 139, 72, 129, 75, 129, 72, 129, 15, 255, 74, 64, 129
            db 74, 0, 23, 156, 79, 8, 150, 71, 26, 131, 67, 131, 69, 139, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0
            db 20, 159, 79, 6, 152, 71, 25, 131, 67, 132, 69, 127, 0, 17, 160, 79, 130, 71, 4, 154, 71, 24, 131, 67
            db 132, 69, 139, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 15, 160, 79, 132, 71, 2, 156, 71, 23, 131, 67
            db 131, 69, 140, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 13, 160, 79, 134, 71, 52, 131, 67, 132, 69, 127
            db 0, 43, 136, 71, 54, 132, 69, 140, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 41, 138, 71, 53, 132, 69
            db 140, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 39, 140, 71, 49, 129, 65, 2, 132, 69, 141, 72, 127, 0
            db 12, 153, 79, 142, 71, 48, 130, 65, 5, 141, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 9, 154, 79, 144
            db 71, 47, 131, 65, 132, 69, 141, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 7, 154, 79, 146, 71, 46, 131
            db 65, 133, 69, 127, 0, 4, 155, 79, 148, 71, 45, 131, 65, 132, 69, 142, 72, 129, 75, 129, 72, 129, 15, 255
            db 74, 0, 2, 155, 79, 150, 71, 44, 131, 65, 132, 69, 142, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 155
            db 79, 152, 71, 43, 131, 65, 133, 69, 127, 0, 25, 154, 71, 42, 131, 65, 133, 69, 142, 72, 129, 75, 129, 72
            db 129, 15, 255, 74, 0, 23, 156, 71, 41, 131, 65, 132, 69, 143, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0
            db 21, 158, 71, 40, 131, 65, 133, 69, 127, 0, 19, 160, 71, 39, 131, 65, 133, 69, 143, 72, 129, 75, 129, 72
            db 129, 15, 255, 74, 0, 17, 162, 71, 38, 131, 65, 133, 69, 143, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0
            db 15, 164, 71, 37, 131, 65, 133, 69, 144, 72, 127, 0, 13, 166, 71, 36, 132, 65, 4, 144, 72, 129, 75, 129
            db 72, 129, 15, 255, 74, 0, 86, 132, 65, 132, 69, 144, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 85, 132
            db 65, 133, 69, 127, 0, 84, 132, 65, 132, 69, 145, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 11, 168, 71
            db 32, 132, 65, 132, 69, 145, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 9, 170, 71, 31, 132, 65, 133, 69
            db 127, 0, 7, 172, 71, 34, 133, 69, 145, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 5, 174, 71, 29, 129
            db 64, 3, 132, 69, 146, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 3, 176, 71, 28, 130, 64, 2, 133, 69
            db 127, 0, 1, 178, 71, 27, 131, 64, 1, 133, 69, 146, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 179, 71
            db 26, 132, 64, 133, 69, 146, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 76, 132, 64, 133, 69, 147, 72, 127
            db 0, 75, 132, 64, 133, 69, 147, 72, 129, 75, 129, 72, 129, 15, 255, 74, 0, 73, 133, 64, 133, 69, 147, 72
            db 129, 75, 129, 72, 129, 15, 255, 74, 0, 72, 133, 64, 134, 69, 127, 0, 71, 133, 64, 133, 69, 148, 72, 129
            db 75, 129, 72, 129, 15, 255, 74, 0

cam_cur:    dw 0        ; current view shift (lane eighths)
cam_target: dw 0        ; where the view should end up

car_d:       dw 260, 400, 540, 680, 820      ; world distance of each car
car_ln:      db 1, 3, 2, 1, 3                ; lane of each car (1..3)
car_col:     db 52, 4, 53, 15, 4             ; body colour: blue, red, teal, white, red
car_hit:     db 0, 0, 0, 0, 0                ; 1 = already hit this pass
car_d_init:  dw 260, 400, 540, 680, 820      ; starting values (for reset)
car_ln_init: db 1, 3, 2, 1, 3
car_body:    db 52                           ; colour of the car being drawn
cr_lane:     dw 0
cr_row:      dw 0
cr_k:        dw 0
cr_w9:       dw 0
cr_s:        dw 0
cr_last:     dw 0
cr_best:     dw 0
cr_left:     db 0

; the car picture: colour (0 = body), left, right, top, bottom
car_parts:
            db 0,   3, 28,  0,  1       ; rounded top
            db 0,   1, 30,  1,  2
            db 0,   0, 31,  2, 18       ; main body
            db 0,   1, 30, 18, 19       ; rounded bottom
            db 0,   3, 28, 19, 20
            db 58,  5, 26,  3, 11       ; rear window
            db 12,  1,  6, 13, 17       ; left tail light
            db 12, 25, 30, 13, 17       ; right tail light
            db 68,  2,  6, 18, 20       ; left tyre
            db 68, 25, 29, 18, 20       ; right tyre
            db 7,   7, 24, 17, 18       ; bumper highlight
            db 15, 13, 18, 14, 16       ; rear number plate
cf_x1:      dw 0
cf_x2:      dw 0
cf_y1:      dw 0
cf_y2:      dw 0