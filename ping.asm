[org 0x0100]
jmp main

INTRO_LABEL_1: db 'WELCOME TO THE WORLD OF PING PONG ',0
INTRO_LABEL_2: db 'USE w AND w KEYS FOR LEFT PLAYER ',0
INTRO_LABEL_3: db 'USE i AND k KEYS FOR RIGHT PLAYER ',0
INTRO_LABEL_4: db 'PRESS ENTER TO GET STARTED ',0
PAUSE_LABEL_1: db 'GAME PAUSED ',0

ball_x: dw 40
ball_y: dw 12
ball_dx: dw 1
ball_dy: dw 1

paddle1_x: dw 1
paddle2_x: dw 77
paddle1_y: dw 3
paddle2_y: dw 3
paddle_height: dw 5

color_paddle1: db 0x4F
color_paddle2: db 0x3F
color_ball: db 0x2F
color_bg: db 0x00
color_text: db 0x0F

score1: dw 0
score2: dw 0
winner: dw 0
game_over: dw 0
max_score: dw 5

screen_width: dw 80
screen_height: dw 25
delay_count: dw 0xFFFF

sleep: pusha
       mov cx,0xAAAA
delay__:
      sub cx,1
	  cmp cx,0
	  jne delay__
	  popa
	  ret

clrscr:
        push es
        push ax
        push di
    
        mov ax, 0xb800
        mov es, ax
        xor di, di
        mov ax, 0x0720
        mov cx, 2000
        cld
        
        rep stosw
    
        pop di
        pop ax
        pop es
        ret

Print_char:pusha
        push es
        push ax
        push bx
        push di
    
        mov di, 0xb800
        mov es, di
    
        mov di, 80
        mul di
        add ax, bx
        shl ax, 1
        mov di, ax
    
        mov al, cl
        mov ah, ch
        mov [es:di], ax
    
        pop di
        pop bx
        pop ax
        pop es
		popa
        ret


Draw_paddle:
        push ax
        push bx
        push cx
        push dx
    
        mov dx, [paddle_height]
    
draw_paddle_loop:
        mov ch, cl
        mov cl, 0xDB
        call Print_char
    
        inc ax
        sub dx,1
        cmp dx, 0
        jne draw_paddle_loop
    
        pop dx
        pop cx
        pop bx
        pop ax
        ret

draw_ball:
        push ax
        push bx
        push cx
    
        mov ax, [ball_y]
        mov bx, [ball_x]
        mov cl, 0x4F
        mov ch, [color_ball]
        call Print_char
    
        pop cx
        pop bx
        pop ax
        ret


Erase_paddle:
        push ax
        push bx
        push cx
        push dx
    
        mov dx, [paddle_height]
    
erase_paddle_loop:
        mov cl, ' '
        mov ch, [color_bg]
        call Print_char
    
        inc ax
        dec dx
        cmp dx, 0
        jne erase_paddle_loop
    
        pop dx
        pop cx
        pop bx
        pop ax
        ret


Erase_ball:
        push ax
        push bx
        push cx
    
        mov ax, [ball_y]
        mov bx, [ball_x]
        mov cl, ' '
        mov ch, [color_bg]
        call Print_char
    
        pop cx
        pop bx
        pop ax
        ret


Draw_center_line:
        push ax
        push bx
        push cx
    
        mov ax, 0
        mov bx, 40
    
center_line_loop:
        cmp ax, 25
        jge center_line_done
    
        mov cl, 0xB3
        mov ch, 0x08
        call Print_char
    
        add ax, 2
        jmp center_line_loop
    
center_line_done:
        pop cx
        pop bx
        pop ax
        ret


Print_score:
        push es
        push ax
        push bx
        push di
    
        mov ax, 0xb800
        mov es, ax
    
        mov di, 140
        mov ax, [score1]
        add al, '0'
        mov ah, 0x0F
        mov [es:di], ax
        add di, 4
    
        mov word [es:di], 0x0F2D
        add di, 4
    
        mov ax, [score2]
        add al, '0'
        mov ah, 0x0F
        mov [es:di], ax
    
        pop di
        pop bx
        pop ax
        pop es
        ret


Move_ball:
        push ax
        push bx
    
        call Erase_ball
    
        mov ax, [ball_x]
        add ax, [ball_dx]
        mov [ball_x], ax
    
        mov ax, [ball_y]
        add ax, [ball_dy]
        mov [ball_y], ax
    
        mov ax, [ball_y]
        cmp ax, 0
        jle bounce_vertical
        
        cmp ax, 24
        jge bounce_vertical
        
        jmp check_paddles
    
bounce_vertical:
        mov ax, [ball_dy]
        neg ax
        mov [ball_dy], ax
    
        mov ax, [ball_y]
        cmp ax, 0
        jle fix_top
        
        mov word [ball_y], 23
        jmp check_paddles
    
fix_top:
        mov word [ball_y], 1
    
check_paddles:
        mov ax, [ball_x]
        cmp ax, 3
        jne check_right_paddle
    
        mov ax, [ball_y]
        mov bx, [paddle1_y]
        cmp ax, bx
        jl check_right_paddle
        
        add bx, [paddle_height]
        
        cmp ax, bx
        jge check_right_paddle
    
        mov word [ball_dx], 1
        mov word [ball_x], 4
        jmp move_ball_done
    
check_right_paddle:
        mov ax, [ball_x]
        cmp ax, 76
        jne check_score
    
        mov ax, [ball_y]
        mov bx, [paddle2_y]
        cmp ax, bx
        jl check_score
        
        add bx, [paddle_height]
        cmp ax, bx
        jge check_score
    
        mov word [ball_dx], -1
        mov word [ball_x], 75
        
        jmp move_ball_done
    
check_score:
        mov ax, [ball_x]
        cmp ax, 0
        jle player2_scored
    
        cmp ax, 79
        jge player1_scored
        
        jmp move_ball_done
    
player2_scored:
        mov ax, [score2]
        inc ax
        mov [score2], ax
        
        call Reset_ball
        
        jmp move_ball_done
    
player1_scored:
        mov ax, [score1]
        inc ax
        mov [score1], ax
        
        call Reset_ball
    
move_ball_done:
        call draw_ball
    
        pop bx
        pop ax
        ret


Reset_ball:
        push ax
    
        mov word [ball_x], 40
        mov word [ball_y], 12
    
        mov ax, [ball_dx]
        neg ax
        mov [ball_dx], ax
    
        pop ax
        ret


PAUSED_DRAW:pusha
 

       mov ax,0xb800
	   mov es,ax
	   mov di,1992
	   mov si,0
	 mov ah,0x0F
         
PAUSED_LOOP_1: mov al,[PAUSE_LABEL_1+si]        
                     mov word[es:di],ax
					 add di,2
					 add si,1
					 cmp byte[PAUSE_LABEL_1+si],0
                     jne PAUSED_LOOP_1

PAUSE_LOOP: mov ax,0x00
            int 16h
            cmp al,32
            jne PAUSE_LOOP

mov di,1992
mov cx,12
mov ax,0x0720
rep stosw
popa 
ret

Check_input:
        push ax
        push bx
    
        mov ah, 0x01
        int 0x16
        jz check_input_done
    
        mov ah, 0x00
        int 0x16
        
		cmp al,32
		je SCREEN_PAUSED
        cmp al, 'w'
        jne check_w_upper
        
        call Handle_paddle1_up
        
        jmp check_input_done
    
check_w_upper:
        cmp al, 'W'
        jne check_s_lower
        
        call Handle_paddle1_up
        
        jmp check_input_done
    
check_s_lower:
        cmp al, 's'
        jne check_s_upper
        
        call Handle_paddle1_down
        
        jmp check_input_done
    
check_s_upper:
        cmp al, 'S'
        jne check_i_lower
        
        call Handle_paddle1_down
        
        jmp check_input_done
    
check_i_lower:
        cmp al, 'i'
        jne check_i_upper
        
        call Handle_paddle2_up
        
        jmp check_input_done
    
check_i_upper:
        cmp al, 'I'
        jne check_k_lower
        
        call Handle_paddle2_up
        
        jmp check_input_done
    
check_k_lower:
        cmp al, 'k'
        jne check_k_upper
        
        call Handle_paddle2_down
        
        jmp check_input_done
    
check_k_upper:
        cmp al, 'K'
        jne check_esc
        
        call Handle_paddle2_down
        
        jmp check_input_done
    
check_esc:
        cmp al, 27
        jne check_input_done
        
        jmp Exit_game
SCREEN_PAUSED:call PAUSED_DRAW
              jmp check_input_done
    
check_input_done:
        pop bx
        pop ax
        ret


Handle_paddle1_up:
        push ax
        push bx
    
        mov ax, [paddle1_y]
        cmp ax, 0
        jle handle_paddle1_up_done
    
        mov bx, [paddle1_x]
        call Erase_paddle
    
        mov ax, [paddle1_y]
        dec ax
        mov [paddle1_y], ax
    
handle_paddle1_up_done:
        pop bx
        pop ax
        ret
    

Handle_paddle1_down:
        push ax
        push bx
    
        mov ax, [paddle1_y]
        add ax, [paddle_height]
        cmp ax, 24
        jge handle_paddle1_down_done
    
        mov ax, [paddle1_y]
        mov bx, [paddle1_x]
        call Erase_paddle
    
        mov ax, [paddle1_y]
        inc ax
        mov [paddle1_y], ax
    
handle_paddle1_down_done:
        pop bx
        pop ax
        ret

    
Handle_paddle2_up:
        push ax
        push bx
    
        mov ax, [paddle2_y]
        cmp ax, 0
        jle handle_paddle2_up_done
    
        mov bx, [paddle2_x]
        call Erase_paddle
    
        mov ax, [paddle2_y]
        dec ax
        mov [paddle2_y], ax
    
handle_paddle2_up_done:
        pop bx
        pop ax
        ret
 
 
Handle_paddle2_down:
        push ax
        push bx
    
        mov ax, [paddle2_y]
        add ax, [paddle_height]
        cmp ax, 24
        jge handle_paddle2_down_done
    
        mov ax, [paddle2_y]
        mov bx, [paddle2_x]
        call Erase_paddle
    
        mov ax, [paddle2_y]
        inc ax
        mov [paddle2_y], ax
    
handle_paddle2_down_done:
        pop bx
        pop ax
        ret


Exit_game:
        mov ax, 0x4c00
        int 0x21


delay:
        push cx
        mov cx, [delay_count]

delay_loop:
        loop delay_loop
        pop cx
        ret


Check_win:
        push ax
    
        mov ax, [score1]
        cmp ax, [max_score]
        jge player1_wins
    
        mov ax, [score2]
        cmp ax, [max_score]
        jge player2_wins
    
        jmp check_win_done
    
player1_wins:
        mov word [winner], 1
        mov word [game_over], 1
        jmp check_win_done
    
player2_wins:
        mov word [winner], 2
        mov word [game_over], 1
    
check_win_done:
        pop ax
        ret


Display_winner:
        push es
        push ax
        push di
    
        call clrscr
    
        mov ax, 0xb800
        mov es, ax
        mov di, 1828
    
        mov word [es:di], 0x0F50
        add di, 2
        mov word [es:di], 0x0F6C
        add di, 2
        mov word [es:di], 0x0F61
        add di, 2
        mov word [es:di], 0x0F79
        add di, 2
        mov word [es:di], 0x0F65
        add di, 2
        mov word [es:di], 0x0F72
        add di, 2
        mov word [es:di], 0x0F20
        add di, 2
    
        mov ax, [winner]
        add al, '0'
        mov ah, 0x0F
        mov [es:di], ax
        add di, 2
    
        mov word [es:di], 0x0F20
        add di, 2
        mov word [es:di], 0x0F57
        add di, 2
        mov word [es:di], 0x0F69
        add di, 2
        mov word [es:di], 0x0F6E
        add di, 2
        mov word [es:di], 0x0F73
        add di, 2
        mov word [es:di], 0x0F21
    
        mov di, 1970
    
        mov si, restart_msg
        mov cx, restart_msg_len
    
print_restart_msg:
        lodsb
        mov ah, 0x0E
        mov [es:di], ax
        add di, 2
        loop print_restart_msg
    
        pop di
        pop ax
        pop es
        ret


restart_msg: db 'Press R to Restart or ESC to Exit'
restart_msg_len equ $ - restart_msg


Wait_for_input:
        push ax
    
wait_loop:
        mov ah, 0x00
        int 0x16
    
        cmp al, 'r'
        je restart_game
        cmp al, 'R'
        je restart_game
        cmp al, 27
        je Exit_game
    
        jmp wait_loop
    
restart_game:
        mov word [score1], 0
        mov word [score2], 0
        mov word [game_over], 0
        mov word [winner], 0
        mov word [paddle1_y], 10
        mov word [paddle2_y], 10
        call Reset_ball
    
        pop ax
        ret


START_DRAW:pusha
 

       mov ax,0xb800
	   mov es,ax
	   mov di,850
	   mov si,0
	 mov ah,0x0F
         
INTRODUCTION_LOOP_1: mov al,[INTRO_LABEL_1+si]        
                     mov word[es:di],ax
					 add di,2
					 add si,1
					 cmp byte[INTRO_LABEL_1+si],0
                     jne INTRODUCTION_LOOP_1					 


	   mov di,2130
	   mov si,0
	 mov ah,0x0F
         
INTRODUCTION_LOOP_2: mov al,[INTRO_LABEL_2+si]        
                     mov word[es:di],ax
					 add di,2
					 add si,1
					 cmp byte[INTRO_LABEL_2+si],0
                     jne INTRODUCTION_LOOP_2
					 
	   mov di,1970
	   mov si,0
	 mov ah,0x0f
         
INTRODUCTION_LOOP_3: mov al,[INTRO_LABEL_3+si]        
                     mov word[es:di],ax
					 add di,2
					 add si,1
					 cmp byte[INTRO_LABEL_3+si],0
                     jne INTRODUCTION_LOOP_3



	   mov di,3736
	   mov si,0
	 mov ah,0x0F
         
INTRODUCTION_LOOP_4: mov al,[INTRO_LABEL_4+si]        
                     mov word[es:di],ax
					 add di,2
					 add si,1
					 cmp byte[INTRO_LABEL_4+si],0
                     jne INTRODUCTION_LOOP_4	


STAY_RESIDENT_START:                 mov ax,0x00
                int 16h
                cmp al,13
                jne STAY_RESIDENT_START				
       popa
	   ret

main: call clrscr
		call START_DRAW

start:
        call clrscr
		
        
game_loop:
        mov ax, [game_over]
        cmp ax, 1
        je show_winner
    
        call Draw_center_line
    
        mov ax, [paddle1_y]
        mov bx, [paddle1_x]
        mov cl, [color_paddle1]
        call Draw_paddle
    
        mov ax, [paddle2_y]
        mov bx, [paddle2_x]
        mov cl, [color_paddle2]
        call Draw_paddle
    
        call draw_ball
        call Print_score
        call Check_input
        call Move_ball
        call Check_win 
        call delay
        call sleep
        jmp game_loop
    
show_winner:
        call Display_winner
        call Wait_for_input
        call clrscr
        jmp game_loop

mov ax, 0x4c00
int 0x21