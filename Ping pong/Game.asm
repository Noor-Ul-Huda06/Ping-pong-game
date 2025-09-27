org 0x100
jmp start

;window dimensions
window_width: dw 140h               ; width of window in pixels(320)
window_height: dw 0C8h              ; height of window in pixels(200)

window_bounds: dw 6                  ; variable used to check collisions early

time_aux: db 0                       ; variable used when checking if the time has changed

;game states
game_active: db 1                    ; is the game active (1->yes, 0-> No)
current_scene: db 0                  ; (0->main menu, 1->game)
exiting_game: db 0                   ;flag indicating whether the game is exiting


;initial positions of ball
ball_original_x: dw 0A0h             ; X position of the ball at the beginning of the game
ball_original_y: dw 64h              ; Y position of the ball at the beginning of the game

;current position of ball
ball_x: dw 0Ah                       ; current X position (column) of the ball 
ball_y: dw 0Ah                       ; current Y position (line) of the ball

ball_size: dw 04h                    ; size of the ball (how many pixels does the ball have in width and height)

ball_velocity_x: dw 05h              ; X (horizontal) velocity of the ball
ball_velocity_y: dw 02h              ; Y (vertical) velocity of the ball

paddle_left_x: dw 0Ah                ; current X position of the left paddle
paddle_left_y: dw 0Ah                ; current Y position of the left paddle

paddle_right_x: dw 130h              ; current X position of the right paddle
paddle_right_y: dw 0Ah               ; current X position of the right paddle

paddle_width: dw 04h                 ; default width of the paddle
paddle_height: dw 1Fh                ; default height of the paddle
paddle_velocity: dw 05h              ; default velocity of the paddle

winner_index: db 0                   ;to indicate which player

text_score: db 'SCORE', '$'
text_player_one_points: db '0','$'       ; text with player one points
text_player_two_points: db '0','$'       ; text with player two points
text_game_over_title: db 'GAME OVER!','$'    ; text with game over title
text_game_over_winner: db 'Player 0 Won!','$'    ; text with winner msg
text_game_over_play_again: db 'Press R to play again','$'  
text_game_over_main_menu: db 'Press E to exit to the main menu','$'
text_credit: db 'Ping Pong Game by Noor,Rahmeen,Maira', '$'
text_main_menu_title: db 'Main Menu','$'
text_main_menu_singleplayer: db 'SinglePlayer - S Key','$'
text_main_menu_multiplayer: db 'MultiPlayer - M Key','$'
text_main_menu_exit: db 'Exit Game - E Key','$'

player_one_points: db 00h             ; current points of player 1
player_two_points: db 00h             ; current points of player 2
ai_controlled: db 0                   ; right paddle is controlled by AI

start:

call clrscr            
check_time:                   ; time loop of the game
    cmp byte[exiting_game],01h
    je start_exit_process
    cmp byte[current_scene],00h
    je show_main_menu
    cmp byte[game_active],00h
    je show_game_over
    mov ah,44                 ; get the system time
    int 21h                    ; CH = hour CL = minute DH = second DL = 1/100 seconds
    cmp dl,[time_aux]           ; check if the current time is equal to the previous one (time_aux)
    je check_time              ; if it is equal, we check again

    ; if it is not, it's because the time has passed, then draw the ball
    mov byte[time_aux],dl            ; if not update time
    call clrscr          

    call move_ball             
    call draw_ball             

    call move_paddles         
    call draw_paddles          

    call draw_ui
    jmp check_time              ; after everything, check time again

  ; Show the game over screen
show_game_over:
    call draw_game_over_menu  ; to draw the game over menu
    jmp check_time             

; Show the main menu
show_main_menu:
    call draw_main_menu       ;  to draw the main menu
    jmp check_time            

; Start the exit process
start_exit_process:
    call conclude_exit_game   ; to conclude and exit the game
    ret                      
   
 ; Wait for a key press before returning to text mode
    mov ah, 0
    int 16h

    ; Return to text mode (03h) before exiting
    mov ah, 0
    mov al, 03h
    int 10h

    ; Exit the program
    mov ax, 4C00h
    int 21h

draw_ball :                  ; procedure to draw the ball
    mov cx,[ball_x]                 ; set the initial column (X)
    mov dx,[ball_y]                 ; set the initial line (Y)

draw_ball_horizontal:
    mov ah,0Ch                    ; set the configuration to writing the pixel
    mov al,03h                    ; choose green as the color of the pixel
    mov bh,00h                    ; set the page number
    int 10h                       ; execute the configuration

    inc cx                        ; CX = CX + 1
    mov ax,cx                     
    sub ax,[ball_x]
    cmp ax,word[ball_size]              ; CX - ball_x > ball_size (Y-> We go to the next line. N-> we continue to the next column)
    jng draw_ball_horizontal

    mov cx,[ball_x]                 ; the CX register goes back to the initial column
    inc dx                        ; we advance one line
    mov ax,dx                     
    sub ax,[ball_y]                     
    cmp ax,word[ball_size]              ; DX - ball_y > ball_size (Y-> We exit this procedure. N-> we continue to the next line)
    jng draw_ball_horizontal

    ret


draw_paddles:
    mov cx,[paddle_left_x]         ; set the initial column (X)
    mov dx,[paddle_left_y]         ; set the initial line (Y)

draw_paddle_left_horizontal:
    mov ah,0Ch                    ; set the configuration to writing the pixel
    mov al,02h                    ; choose green as the color of the pixel
    mov bh,00h                    ; set the page number
    int 10h                       ; execute the configuration

    inc cx                        ; CX = CX + 1
    mov ax,cx                     ; CX - paddle_left_x > paddle_width (Y-> We go to the next line. N-> we continue to the next column)
    sub ax,[paddle_left_x]         
    cmp ax,word[paddle_width]
    jng draw_paddle_left_horizontal

    mov cx,[paddle_left_x]         ; the CX register goes back to the initial column
    inc dx                        ; we advance one line
    mov ax,dx                     ; DX - paddle_left_y > paddle_height (Y-> We exit this procedure. N-> we continue to the next line)
    sub ax,[paddle_left_y]                     
    cmp ax,word[paddle_height]
    jng draw_paddle_left_horizontal

    mov cx,[paddle_right_x]        ; set the initial column (X)
    mov dx,[paddle_right_y]        ; set the initial line (Y)

draw_paddle_right_horizontal:
    mov ah,0Ch                    ; set the configuration to writing  pixel
    mov al,02h                    ; choose green as the color of the pixel
    mov bh,00h                    ; set the page number
    int 10h                       ; execute the configuration

    inc cx                        ; CX = CX + 1
    mov ax,cx                     ; CX - paddle_right_x > paddle_width (Y-> We go to the next line. N-> we continue to the next column)
    sub ax,[paddle_right_x]        
    cmp ax,word[paddle_width]
    jng draw_paddle_right_horizontal

    mov cx,[paddle_right_x]        ; the CX register goes back to the initial column
    inc dx                        ; we advance one line
    mov ax,dx                     ; DX - paddle_right_y > paddle_height (Y-> We exit this procedure. N-> we continue to the next line)
    sub ax,[paddle_right_y]                     
    cmp ax,word[paddle_height]
    jng draw_paddle_right_horizontal

    ret

draw_ui:


; draw the points of the left player (player 1)

mov ah, 02h    ;  cursor position 
mov bh, 00h    ; page number 
mov dh, 04h    ; row (vertical position) for the cursor
mov dl, 06h    ; column (horizontal position) for the cursor
int 10h        ; Call video services interrupt to set the cursor position

mov ah, 09h    ; display string 
lea dx, [text_player_one_points]  ; ;oad effective address of the string
int 21h        ; interrupt to display the string

;draw score
mov ah, 02h    ;  cursor position 
mov bh, 00h    ; page number 
mov dh, 02h    ; row (vertical position) for the cursor
mov dl, 0Fh    ; column (horizontal position) for the cursor
int 10h        ; Call video services interrupt to set the cursor position

mov ah, 09h    ; display string 
lea dx, [text_score]  ; ;oad effective address of the string
int 21h        ; interrupt to display the string


; draw the points of the right player (player 2)

mov ah,02h
mov bh,00h
mov dh,04h
mov dl,1Fh
int 10h

mov ah,09h
lea dx,[text_player_two_points]
int 21h

ret


draw_game_over_menu:
    call clrscr

    ; shows the menu title
mov ah, 02h    ; cursor position 
mov bh, 00h    ; page number 
mov dh, 04h    ; row (vertical position) for the cursor
mov dl, 04h    ; column (horizontal position) for the cursor
int 10h        ;  interrupt to set the cursor position

mov ah, 09h    ; Display string 
lea dx, [text_game_over_title]  ; Load effective address of the string
int 21h        ; interrupt to display the string


    ; shows the winner
    mov ah, 02h
    mov bh, 00h
    mov dh, 06h
    mov dl, 04h
    int 10h

    call update_winner_text    ;updates which player won

    mov ah, 09h
    lea dx, [text_game_over_winner]
    int 21h

    ; shows the play again msg
    mov ah, 02h
    mov bh, 00h
    mov dh, 08h
    mov dl, 04h
    int 10h

    mov ah, 09h
    lea dx, [text_game_over_play_again]
    int 21h

    ; shows the main menu msg
    mov ah, 02h
    mov bh, 00h
    mov dh, 0Ah
    mov dl, 04h
    int 10h

    mov ah, 09h
    lea dx, [text_game_over_main_menu]
    int 21h

    ; waits for a key press
    mov ah, 00h
    int 16h

    ; if the key is either 'r' or 'R', restart the game
    cmp al, 'R'
    je restart_game
    cmp al, 'r'
    je restart_game

    ; if the key is either 'e' or 'E', exit to the main menu
    cmp al, 'E'
    je exit_to_main_menu
    cmp al, 'e'
    je exit_to_main_menu

    ret

restart_game:
    mov byte [game_active], 01h
    ret

exit_to_main_menu:
    mov byte [game_active], 00h
    mov byte [current_scene], 00h
    ret

update_winner_text:
    mov al, [winner_index]
    add al, 30h       ;convert to ascii
    mov [text_game_over_winner + 7], al
    ret

draw_main_menu:
    call clrscr
    ; shows the credits
    mov ah, 02h
    mov bh, 00h
    mov dh, 02h
    mov dl, 04h
    int 10h

    mov ah, 09h
    lea dx, [text_credit]
    int 21h

    ; shows the menu title
    mov ah, 02h
    mov bh, 00h
    mov dh, 04h
    mov dl, 04h
    int 10h

    mov ah, 09h
    lea dx, [text_main_menu_title]
    int 21h

    ; shows the single player msg
    mov ah, 02h
    mov bh, 00h
    mov dh, 06h
    mov dl, 04h
    int 10h

    mov ah, 09h
    lea dx, [text_main_menu_singleplayer]
    int 21h

    ; shows the multi player msg
    mov ah, 02h
    mov bh, 00h
    mov dh, 08h
    mov dl, 04h
    int 10h

    mov ah, 09h
    lea dx, [text_main_menu_multiplayer]
    int 21h

    ; shows the exit msg
    mov ah, 02h
    mov bh, 00h
    mov dh, 0Ah
    mov dl, 04h
    int 10h

    mov ah, 09h
    lea dx, [text_main_menu_exit]
    int 21h

main_menu_wait_for_key:
    ; waits for a key press
    mov ah, 00h
    int 16h

    ; check which key was pressed
    cmp al, 'S'
    je start_singleplayer
    cmp al, 's'
    je start_singleplayer
    cmp al, 'M'
    je start_multiplayer
    cmp al, 'm'
    je start_multiplayer
    cmp al, 'E'
    je exit_game
    cmp al, 'e'
    je exit_game
    jmp main_menu_wait_for_key

start_singleplayer:
    mov byte [current_scene], 01h
    mov byte [game_active], 01h
    mov byte [ai_controlled], 01h
    ret

start_multiplayer:
mov byte [current_scene], 01h
    mov byte [game_active], 01h
    mov byte [ai_controlled], 00h
    ret
    

exit_game:
    mov byte [exiting_game], 01h
    ret

clrscr:
    mov ah, 00h ; set the configuration to video mode
    mov al, 13h ; choose video mode (320 x 200)
    int 10h      ;used for video services

    mov ah, 0Bh ; set the configuration(to set color palette)
    mov bh, 00h ; to the background color
    mov bl, 0Eh ; choose black as background
    int 10h ; execute the configuration

    ret

conclude_exit_game:
    mov ah, 00h     ; set video mode (video services)
    mov al, 02h     ; choose  text mode
    int 10h         ; call video services interrupt 

    mov ah, 4Ch     ; terminate program 
    int 21h        


move_ball:
    ; move the ball horizontally
    mov ax, [ball_velocity_x]
    add word [ball_x], ax ; move the ball horizontally

    ; check if it has passed the left boundaries (ball_x < 0 + window_bounds)
    ; if it's colliding, restart its position
    mov ax, [window_bounds]
    cmp word [ball_x], ax ; ball_x is compared with the left boundaries of the screen
    jl give_point_to_player_two ; if it is less, reset position

    ; check if it has passed the right boundaries (ball_x > window_width - ball_size - window_bounds)
    ; if it's colliding, restart its position
    mov ax, [window_width]
    sub ax, [ball_size]
    sub ax, [window_bounds]
    cmp word [ball_x], ax ; ball_x is compared with the right boundaries of the screen
    jg give_point_to_player_one ; if it is greater, reset position
    jmp move_ball_vertically

give_point_to_player_one:
    inc byte [player_one_points]
    call reset_ball_position
    call update_text_player_one_points ; Update player one's score
    cmp byte [player_one_points], 05h
    jge game_over
    ret

give_point_to_player_two:
    inc byte [player_two_points]
    call reset_ball_position
    call update_text_player_two_points ; Update player two's score
    cmp byte [player_two_points], 05h
    jge game_over
    ret

game_over:
    cmp byte [player_one_points], 05h
    jnl winner_is_player_one
    jmp winner_is_player_two

winner_is_player_one:
    mov byte [winner_index], 01h
    jmp continue_game_over

winner_is_player_two:
    mov byte [winner_index], 02h
    jmp continue_game_over

continue_game_over:
    mov byte [player_one_points], 00h
    mov byte [player_two_points], 00h
    call update_text_player_one_points ; Update player one's score
    call update_text_player_two_points ; Update player two's score
    mov byte [game_active], 0 ; stops the game
    ret

reset_position:
    call reset_ball_position
    ret

move_ball_vertically:
    mov ax, [ball_velocity_y]
    add word [ball_y], ax

    ; check if it has passed the top boundary (ball_y < 0 + window_bounds)
    ; if it's colliding, reverse the velocity in Y
    mov ax, [window_bounds]
    cmp word [ball_y], ax ; ball_y is compared with the top boundaries of the screen
    jl neg_velocity_y ; if it's less, reverse the velocity in Y

    ; check if it has passed the bottom boundary (ball_y > window_height - ball_size - window_bounds)
    ; if it's colliding, reverse the velocity in Y
    mov ax, [window_height]
    sub ax, [ball_size]
    sub ax, [window_bounds]
    cmp word [ball_y], ax ; ball_y is compared with the bottom boundaries of the screen
    jg neg_velocity_y ; if it's greater, reverse the velocity in Y

    ; Check if the ball is colliding with right paddle
    ; maxx1 > maxx2 && minx1 < maxx2 && maxy1 > miny2 && miny1 < maxy2
    ; ball_x + ball_size > paddle_right_x && ball_x < paddle_right_x + paddle_width
    ; && ball_y + ball_size > paddle_right_y && ball_y < paddle_right_y + paddle_height

    mov ax, [ball_x]
    add ax, [ball_size]
    cmp ax, word [paddle_right_x]
    jng check_collision_with_left_paddle ; if there is no collision, check for the left paddle

    mov ax, [paddle_right_x]
    add ax, [paddle_width]
    cmp word [ball_x], ax
    jnl check_collision_with_left_paddle ; if there is no collision, check for the left paddle

    mov ax, [ball_y]
    add ax, [ball_size]
    cmp ax, word [paddle_right_y]
    jng check_collision_with_left_paddle ; if there is no collision, check for the left paddle

    mov ax, [paddle_right_y]
    add ax, [paddle_height]
    cmp word [ball_y], ax
    jnl check_collision_with_left_paddle ; if there is no collision, check for the left paddle

    ; if it reaches this point, the ball is colliding with the right paddle
    neg word [ball_velocity_x] ; reverse the ball horizontal velocity
    ret ; exit this procedure

neg_velocity_y:
    neg word [ball_velocity_y] ; reverse the velocity in Y (ball_velocity_y = -ball_velocity_y)
    ret

; Check if the ball is colliding with left paddle
check_collision_with_left_paddle:
    ; minx1 < maxx2 && maxx1 > minx2 && maxy1 > miny2 && miny1 < maxy2
    ; ball_x < paddle_left_x + paddle_width && ball_x + ball_size > paddle_left_x
    ; && ball_y + ball_size > paddle_left_y && ball_y < paddle_left_y + paddle_height

    mov ax, [paddle_left_x]
    add ax, [paddle_width]
    cmp word [ball_x], ax
    jnl exit_ball_collision ; if there is no collision, exit the procedure

    mov ax, [ball_x]
    add ax, [ball_size]
    cmp ax, [paddle_left_x]
    jng exit_ball_collision ; if there is no collision, exit the procedure

    mov ax, [ball_y]
    add ax, [ball_size]
    cmp ax, [paddle_left_y]
    jng exit_ball_collision ; if there is no collision, exit the procedure

    mov ax, [paddle_left_y]
    add ax, [paddle_height]
    cmp word [ball_y], ax
    jnl exit_ball_collision ; if there is no collision, exit the procedure

    ; if it reaches this point, the ball is colliding with the right paddle
    neg word [ball_velocity_x] ; reverse the ball horizontal velocity
    ret ; exit this procedure

exit_ball_collision:
    ret

update_text_player_one_points:
    xor ax, ax
    mov al, [player_one_points]

    ; before printing to screen, convert decimal value to ASCII
    ; done by adding 30h (dec to ascii)
    ; and by subtracting 30h (ascii to dec)
    add al, 30h
    mov [text_player_one_points], al
    ret

update_text_player_two_points:
    xor ax, ax
    mov al, [player_two_points]

    ; before printing to screen, convert decimal value to ASCII
    ; done by adding 30h (dec to ascii)
    ; and by subtracting 30h (ascii to dec)
    add al, 30h
    mov [text_player_two_points], al
    ret

move_paddles: ; process movement of paddles
    ; Left paddle movement
    ; check if any key is being pressed (if not, check the other paddle)
    mov ah, 01h
    int 16h
    jz check_right_paddle_movement ; ZF=1, JZ -> Jump if zero

    ; check which key is being pressed (AL = ASCII Character)
    mov ah, 00h
    int 16h

    cmp al, 1Bh ; check for 'Esc'
    jz exit ; Jump to exit if 'Esc' is pressed

    ; if it is 'w' or 'W' -> move up
    cmp al, 77h ; check for 'w'
    je move_left_paddle_up
    cmp al, 57h ; check for 'W'
    je move_left_paddle_up

    ; if it is 's' or 'S' -> move down
    cmp al, 73h ; check for 's'
    je move_left_paddle_down
    cmp al, 53h ; check for 'S'
    je move_left_paddle_down
    jmp check_right_paddle_movement

move_left_paddle_up: ; procedure to move the left paddle up
    mov ax, [paddle_velocity]
    sub [paddle_left_y], ax ; subtracting the paddle_velocity from the current position of the paddle

    mov ax, [window_bounds]
    cmp [paddle_left_y], ax ; checking if the paddle is at the top boundary
    jl fix_paddle_left_top_position ; if it is at the top boundary, then fix the position
    jmp check_right_paddle_movement

fix_paddle_left_top_position:
    mov [paddle_left_y], ax ; fixing paddle top position to window_bounds
    jmp check_right_paddle_movement

move_left_paddle_down:                 ; procedure to move the left paddle down
    mov ax, [paddle_velocity]
    add [paddle_left_y], ax            ; adding the paddle_velocity to the current position of the paddle
    mov ax, [window_height]
    sub ax, [window_bounds]
    sub ax, [paddle_height]
    cmp word [paddle_left_y], ax       ; checking if the paddle is at the bottom boundary
    jg fix_paddle_left_bottom_position ; if it is at the bottom boundary, then fix the position
    jmp check_right_paddle_movement

fix_paddle_left_bottom_position:
    mov [paddle_left_y], ax            ; fixing paddle top position
    jmp check_right_paddle_movement

exit:
    jmp exit2                           ; Jump to exit2

; Right paddle movement
check_right_paddle_movement:
    cmp byte [ai_controlled], 01h
    je control_by_ai                   ; the paddle is controlled by AI

; the paddle is controlled by the user pressing a key
check_for_keys:
    ; if it is 'u' or 'U' -> move up
    cmp al, 75h                     ; check for 'u'
    je move_right_paddle_up
    cmp al, 55h                     ; check for 'U'
    je move_right_paddle_up
   
    ; if it is 'l' or 'L' -> move down
    cmp al, 64h                         ; check for 'd'
    je move_right_paddle_down
    cmp al, 44h                    ; check for 'D'
    je move_right_paddle_down
    jmp exit_paddle_movement

; the paddle is controlled by AI
control_by_ai:
    ; check if ball is above the paddle (ball_y + ball_size < paddle_right_y)
    ; if it is move up
    mov ax, [ball_y]
    add ax, [ball_size]
    cmp ax, word [paddle_right_y]
    jle move_right_paddle_up

    ; check if ball is below the paddle (ball_y > paddle_right_y + paddle_height)
    ; if it is move down
    mov ax, [paddle_right_y]
    add ax, [paddle_height]
    cmp ax, word [ball_y]
    jle move_right_paddle_down

    ; if none of the above conditions is true, then don't move the paddle
    jmp exit_paddle_movement

move_right_paddle_up:                   ; procedure to move the right paddle up
    mov ax, [paddle_velocity]
    sub [paddle_right_y], ax            ; subtracting the paddle_velocity from the current position of the paddle

    mov ax, [window_bounds]
    cmp word [paddle_right_y], ax       ; checking if the paddle is at the top boundary
    jl fix_paddle_right_top_position    ; if it is at the top boundary, then fix the position
    jmp exit_paddle_movement

fix_paddle_right_top_position:
    mov [paddle_right_y], ax           ; fix the position of the paddle
    jmp exit_paddle_movement

move_right_paddle_down:
    mov ax, [paddle_velocity]
    add [paddle_right_y], ax           ; adding the paddle_velocity to the current position of the paddle
    mov ax, [window_height]
    sub ax, [window_bounds]
    sub ax, [paddle_height]
    cmp word [paddle_right_y], ax       ; checking if the paddle is at the bottom boundary
    jg fix_paddle_right_bottom_position ; if it is at the bottom boundary, then fix the position
    jmp check_right_paddle_movement

fix_paddle_right_bottom_position:
    mov [paddle_right_y], ax           ; fix the position of the paddle
    jmp exit_paddle_movement

exit_paddle_movement:
    ret

exit2:                                ; the procedure to exit the game by clearing the screen
    mov ah, 00h                        ; clearing the screen
    mov al, 02h                        ; loading the default video mode of DOS
    int 10h
    mov ah, 4Ch                         ; exit the program
    mov al, 00h
    int 21h

reset_ball_position:        ; restart ball position to the center of the screen
    mov ax, [ball_original_x]
    mov [ball_x], ax                  ; setting current X-coordinate of the ball to ball_original_x

    mov ax, [ball_original_y]
    mov [ball_y], ax                  ; setting current Y-coordinate of the ball to ball_original_x

    ret