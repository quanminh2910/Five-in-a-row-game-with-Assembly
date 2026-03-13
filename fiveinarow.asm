.data
    # Messages
    player1: .asciiz "Player 1, please input your coordinates: "
    player2: .asciiz "Player 2, please input your coordinates: "
    win1: .asciiz "Player 1 wins!\n"
    win2: .asciiz "Player 2 wins!\n"
    draw_msg: .asciiz "Tie!\n"
    err_format: .asciiz "Invalid format. Please enter coordinates as 'x,y'.\n"     
    err_range: .asciiz "Coordinates outside the range. Must be between 0 and 14.\n" 
    err_occupied: .asciiz "That position is already occupied. Try again.\n"          
    newline: .asciiz "\n"
    space: .asciiz " "
    # 15x15 board (0: empty, 1: X, 2: O)
    board: .byte 0:225  # 15x15 = 225 cells
    current_player: .byte 1  # 1: X, 2: O
    move_count: .word 0  # Tracks number of moves
    input_buffer: .space 10  # Input buffer
    row: .byte 0
    col: .byte 0
    # File handling
    filename: .asciiz "C:\\Users\\User\\Downloads\\Lab3\\result.txt"
    file_buffer: .space 1024  # Buffer for writing to file
    file_err_msg: .asciiz "Error: Could not open file for writing.\n"

.text
main:
game_loop:
    # Display the board
    jal display_board

    # Show current player prompt (gi? nguyên)
    lb $t0, current_player
    li $t1, 1
    beq $t0, $t1, show_player1
    la $a0, player2
    j print_player
show_player1:
    la $a0, player1
print_player:
    li $v0, 4
    syscall

    # Read input (gi? nguyên)
    la $a0, input_buffer
    li $a1, 10
    li $v0, 8
    syscall

    # Parse input
    jal parse_input
    # Ki?m tra mã l?i t? parse_input
    li $t7, 0 # Gi? s? $t7 ?? so sánh
    blt $v0, $t7, handle_parse_error # N?u $v0 < 0, có l?i

    # N?u không có l?i ($v0 >= 0), $v0 là row, $v1 là col
    sb $v0, row
    sb $v1, col

    # Validate move
    lb $t0, row
    lb $t1, col
    # Check bounds (ki?m tra ph?m vi l?n n?a, phòng tr??ng h?p parse_input không b?t h?t)
    blt $t0, 0, handle_range_error_validate
    bge $t0, 15, handle_range_error_validate
    blt $t1, 0, handle_range_error_validate
    bge $t1, 15, handle_range_error_validate

    # Calculate board index (row * 15 + col) (gi? nguyên)
    li $t2, 15
    mul $t3, $t0, $t2
    add $t3, $t3, $t1
    la $t4, board
    add $t4, $t4, $t3
    lb $t5, 0($t4)
    bne $t5, 0, handle_occupied_error  # Ô ?ã b? chi?m

    # Place move
    lb $t6, current_player
    sb $t6, 0($t4)

    # Increment move count
    lw $t7, move_count
    addi $t7, $t7, 1
    sw $t7, move_count

    # Check for win
    move $a0, $t0  # Row
    move $a1, $t1  # Col
    move $a2, $t6  # Player
    jal check_win
    beq $v0, 1, game_over

    # Check for draw
    lw $t7, move_count
    li $t8, 225  # Total cells
    beq $t7, $t8, draw

    # Switch player
    lb $t0, current_player
    li $t1, 1
    beq $t0, $t1, set_player2
    li $t0, 1
    j update_player
set_player2:
    li $t0, 2
update_player:
    sb $t0, current_player
    j game_loop

# Nhãn x? lý l?i chung t? parse_input
handle_parse_error:
    li $t7, -1
    beq $v0, $t7, handle_format_error_msg
    # N?u không ph?i -1, thì m?c ??nh là -2 (range error t? parse)
    j handle_range_error_msg # Nh?y ??n x? lý l?i ph?m vi

# Các nhãn x? lý l?i c? th?
handle_format_error_msg:
    la $a0, err_format
    li $v0, 4
    syscall
    j game_loop

handle_range_error_msg: # L?i ph?m vi t? parse_input
    la $a0, err_range
    li $v0, 4
    syscall
    j game_loop

handle_range_error_validate: # L?i ph?m vi t? ki?m tra sau khi parse
    la $a0, err_range
    li $v0, 4
    syscall
    j game_loop

handle_occupied_error:
    la $a0, err_occupied
    li $v0, 4
    syscall
    j game_loop

draw:
    jal display_board
    la $a0, draw_msg
    li $v0, 4
    syscall
    # Write result to file
    la $a0, draw_msg
    jal write_result_to_file
    # Exit
    li $v0, 10
    syscall

game_over:
    jal display_board
    lb $t0, current_player
    li $t1, 1
    beq $t0, $t1, win_player1
    la $a0, win2
    j print_winner
win_player1:
    la $a0, win1
print_winner:
    li $v0, 4
    syscall
    # Write result to file
    jal write_result_to_file
    # Exit
    li $v0, 10
    syscall

# Display the board
display_board:
    # Print initial spaces
    li $t8, 0
print_initial_spaces:
    bge $t8, 3, print_header_loop_init
    la $a0, space
    li $v0, 4
    syscall
    addi $t8, $t8, 1
    j print_initial_spaces

print_header_loop_init:
    li $t8, 0
print_header_loop:
    bge $t8, 15, print_header_newline
    move $a0, $t8
    li $v0, 1
    syscall
    li $t9, 10
    bge $t8, $t9, header_number_done
    la $a0, space
    li $v0, 4
    syscall
header_number_done:
    la $a0, space
    li $v0, 4
    syscall
    addi $t8, $t8, 1
    j print_header_loop

print_header_newline:
    la $a0, newline
    li $v0, 4
    syscall

    li $t0, 0  # Row index
display_row:
    bge $t0, 15, display_end
    move $a0, $t0
    li $v0, 1
    syscall
    la $a0, space
    li $v0, 4
    syscall
    li $t9, 10
    bge $t0, $t9, display_col
    la $a0, space
    li $v0, 4
    syscall

display_col:
    li $t1, 0  # Column index
display_col_loop:
    bge $t1, 15, next_row
    li $t2, 15
    mul $t3, $t0, $t2
    add $t3, $t3, $t1
    la $t4, board
    add $t4, $t4, $t3
    lb $t5, 0($t4)
    beq $t5, 0, print_dot
    li $t6, 1
    beq $t5, $t6, print_x
    li $a0, 'O'
    j print_char
print_x:
    li $a0, 'X'
    j print_char
print_dot:
    li $a0, '.'

print_char:
    li $v0, 11
    syscall
    la $a0, space
    li $v0, 4
    syscall
    la $a0, space
    li $v0, 4
    syscall
    addi $t1, $t1, 1
    j display_col_loop

next_row:
    la $a0, newline
    li $v0, 4
    syscall
    addi $t0, $t0, 1
    j display_row

display_end:
    jr $ra

# Parse input (convert "x,y" to row and col)
parse_input:
    # Input: input_buffer contains string like "x,y\n"
    # Output: $v0 = row, $v1 = col if successful
    #         On error, $v0 contains an error code:
    #           -1 for format error
    #           -2 for range error (values outside 0-14 detected during parsing)
    la $t0, input_buffer
    li $t1, 0  # Row value
    li $t2, 0  # Col value
    li $t3, 0  # State: 0 (reading row), 1 (reading col)
    li $s7, 0  # Flag: 0 = no digits read for current number, 1 = digits read

parse_loop:
    lb $t4, 0($t0)
     # Unexpected null terminator, check state
    beq $t4, '\n', parse_done

    beq $t4, ',', check_comma

    # Check if character is a digit
    blt $t4, '0', parse_format_error # Not a digit, not comma, not newline
    bgt $t4, '9', parse_format_error # Not a digit, not comma, not newline

    # Convert character to number
    sub $t4, $t4, '0'
    li $s7, 1 # Mark that a digit has been processed for the current number

    beq $t3, 0, update_row # If state is 0, update row
    # Else, update col
    mul $t2, $t2, 10
    add $t2, $t2, $t4
    j next_char

update_row:
    mul $t1, $t1, 10
    add $t1, $t1, $t4
    j next_char

check_comma:
    bne $t3, 0, parse_format_error  # More than one comma
    beq $s7, 0, parse_format_error  # Comma before any digit for row (e.g., ",5")
    li $t3, 1                       # Switch to reading col
    li $s7, 0                       # Reset digit_processed flag for column
    j next_char

next_char:
    addi $t0, $t0, 1
    j parse_loop

parse_done:
    # Validate state: must have seen a comma ($t3=1) and digits for column ($s7=1)
    bne $t3, 1, parse_format_error  # Error if no comma was processed (e.g. "12\n")
    beq $s7, 0, parse_format_error  # Error if comma processed but no digits for col (e.g. "12,\n")

    # Validate range for parsed numbers
    blt $t1, 0, parse_range_error   # Row < 0
    bge $t1, 15, parse_range_error  # Row >= 15
    blt $t2, 0, parse_range_error   # Col < 0
    bge $t2, 15, parse_range_error  # Col >= 15

    move $v0, $t1  # Return Row
    move $v1, $t2  # Return Col
    jr $ra

parse_format_error:
    li $v0, -1 # Error code for format error
    jr $ra

parse_range_error:
    li $v0, -2 # Error code for range error (detected during parse)
    jr $ra

# Check for win
check_win:
    move $s0, $a0
    move $s1, $a1
    move $s2, $a2

    # Check horizontal
    li $t0, -4
check_horizontal:
    bgt $t0, 4, check_vertical
    add $t1, $s1, $t0
    blt $t1, 0, next_h
    bge $t1, 15, next_h
    li $t2, 15
    mul $t3, $s0, $t2
    add $t3, $t3, $t1
    la $t4, board
    add $t4, $t4, $t3
    lb $t5, 0($t4)
    bne $t5, $s2, next_h
    li $t6, 1
    li $t7, 1
count_h:
    add $t8, $t1, $t7
    blt $t8, 0, next_h
    bge $t8, 15, next_h
    mul $t9, $s0, $t2
    add $t9, $t9, $t8
    la $t4, board
    add $t4, $t4, $t9
    lb $t5, 0($t4)
    bne $t5, $s2, next_h
    addi $t6, $t6, 1
    addi $t7, $t7, 1
    blt $t6, 5, count_h
    li $v0, 1
    jr $ra
next_h:
    addi $t0, $t0, 1
    j check_horizontal

check_vertical:
    li $t0, -4
check_v:
    bgt $t0, 4, check_diag1
    add $t1, $s0, $t0
    blt $t1, 0, next_v
    bge $t1, 15, next_v
    li $t2, 15
    mul $t3, $t1, $t2
    add $t3, $t3, $s1
    la $t4, board
    add $t4, $t4, $t3
    lb $t5, 0($t4)
    bne $t5, $s2, next_v
    li $t6, 1
    li $t7, 1
count_v:
    add $t8, $t1, $t7
    blt $t8, 0, next_v
    bge $t8, 15, next_v
    mul $t9, $t8, $t2
    add $t9, $t9, $s1
    la $t4, board
    add $t4, $t4, $t9
    lb $t5, 0($t4)
    bne $t5, $s2, next_v
    addi $t6, $t6, 1
    addi $t7, $t7, 1
    blt $t6, 5, count_v
    li $v0, 1
    jr $ra
next_v:
    addi $t0, $t0, 1
    j check_v

check_diag1:
    li $t0, -4
check_d1:
    bgt $t0, 4, check_diag2
    add $t1, $s0, $t0
    add $t2, $s1, $t0
    blt $t1, 0, next_d1
    bge $t1, 15, next_d1
    blt $t2, 0, next_d1
    bge $t2, 15, next_d1
    li $t3, 15
    mul $t4, $t1, $t3
    add $t4, $t4, $t2
    la $t5, board
    add $t5, $t5, $t4
    lb $t6, 0($t5)
    bne $t6, $s2, next_d1
    li $t7, 1
    li $t8, 1
count_d1:
    add $t9, $t1, $t8
    add $t6, $t2, $t8
    blt $t9, 0, next_d1
    bge $t9, 15, next_d1
    blt $t6, 0, next_d1
    bge $t6, 15, next_d1
    mul $t4, $t9, $t3
    add $t4, $t4, $t6
    la $t5, board
    add $t5, $t5, $t4
    lb $t6, 0($t5)
    bne $t6, $s2, next_d1
    addi $t7, $t7, 1
    addi $t8, $t8, 1
    blt $t7, 5, count_d1
    li $v0, 1
    jr $ra
next_d1:
    addi $t0, $t0, 1
    j check_d1

check_diag2:
    li $t0, -4
check_d2:
    bgt $t0, 4, no_win
    add $t1, $s0, $t0
    sub $t2, $s1, $t0
    blt $t1, 0, next_d2
    bge $t1, 15, next_d2
    blt $t2, 0, next_d2
    bge $t2, 15, next_d2
    li $t3, 15
    mul $t4, $t1, $t3
    add $t4, $t4, $t2
    la $t5, board
    add $t5, $t5, $t4
    lb $t6, 0($t5)
    bne $t6, $s2, next_d2
    li $t7, 1
    li $t8, 1
count_d2:
    add $t9, $t1, $t8
    sub $t6, $t2, $t8
    blt $t9, 0, next_d2
    bge $t9, 15, next_d2
    blt $t6, 0, next_d2
    bge $t6, 15, next_d2
    mul $t4, $t9, $t3
    add $t4, $t4, $t6
    la $t5, board
    add $t5, $t5, $t4
    lb $t6, 0($t5)
    bne $t6, $s2, next_d2
    addi $t7, $t7, 1
    addi $t8, $t8, 1
    blt $t7, 5, count_d2
    li $v0, 1
    jr $ra
next_d2:
    addi $t0, $t0, 1
    j check_d2

no_win:
    li $v0, 0
    jr $ra
# Write board and result message to file
write_result_to_file:
    # $a0: address of result message (win1, win2, or draw_msg)
    move $s0, $a0  # Save result message address

    # Open file for writing
    la $a0, filename
    li $a1, 1      # Flag: 1 for write
    li $a2, 0      # Mode (ignored)
    li $v0, 13
    syscall
    blt $v0, 0, file_open_error
    move $s1, $v0  # Save file descriptor

    # --- Write header to file_buffer ---
    la $s2, file_buffer  # Save buffer base address
    move $s3, $s2        # Working buffer pointer

    # Store initial spaces (3)
    li $t8, 0
store_initial_spaces:
    bge $t8, 3, store_header_loop_init
    la $t9, space
    lb $t9, 0($t9)
    sb $t9, 0($s3)
    addi $s3, $s3, 1
    addi $t8, $t8, 1
    j store_initial_spaces

store_header_loop_init:
    li $t8, 0 # Column index
store_header_loop:
    bge $t8, 15, store_header_newline

    # Store column number
    move $t0, $t8       # Column number to $t0
    li $t1, 10
    blt $t0, $t1, single_digit_header
    # Two digits
    div $t0, $t1
    mflo $t2            # First digit
    mfhi $t3            # Second digit
    addi $t2, $t2, '0'
    sb $t2, 0($s3)
    addi $s3, $s3, 1
    addi $t3, $t3, '0'
    sb $t3, 0($s3)
    addi $s3, $s3, 1
    j store_header_space

single_digit_header:
    # Single digit
    addi $t0, $t0, '0'
    sb $t0, 0($s3)
    addi $s3, $s3, 1
    # Add space for alignment
    la $t9, space
    lb $t9, 0($t9)
    sb $t9, 0($s3)
    addi $s3, $s3, 1

store_header_space:
    # Store the separator space
    la $t9, space
    lb $t9, 0($t9)
    sb $t9, 0($s3)
    addi $s3, $s3, 1

    # Loop for next header number
    addi $t8, $t8, 1
    j store_header_loop

store_header_newline:
    # Store newline character
    la $t9, newline
    lb $t9, 0($t9)
    sb $t9, 0($s3)
    addi $s3, $s3, 1

    # --- Write board to file_buffer ---
    li $t0, 0 # Row index
store_row:
    bge $t0, 15, store_board_end

    # Store row number
    move $t1, $t0       # Row number to $t1
    li $t2, 10
    blt $t1, $t2, single_digit_row
    # Two digits
    div $t1, $t2
    mflo $t3            # First digit
    mfhi $t4            # Second digit
    addi $t3, $t3, '0'
    sb $t3, 0($s3)
    addi $s3, $s3, 1
    addi $t4, $t4, '0'
    sb $t4, 0($s3)
    addi $s3, $s3, 1
    j store_row_space

single_digit_row:
    # Single digit
    addi $t1, $t1, '0'
    sb $t1, 0($s3)
    addi $s3, $s3, 1
    # Add space for alignment
    la $t9, space
    lb $t9, 0($t9)
    sb $t9, 0($s3)
    addi $s3, $s3, 1

store_row_space:
    # Store space after number
    la $t9, space
    lb $t9, 0($t9)
    sb $t9, 0($s3)
    addi $s3, $s3, 1

store_col:
    li $t1, 0 # Column index
store_col_loop:
    bge $t1, 15, store_next_row
    # Calculate board index
    li $t2, 15
    mul $t3, $t0, $t2
    add $t3, $t3, $t1
    la $t4, board
    add $t4, $t4, $t3
    lb $t5, 0($t4)
    beq $t5, 0, store_dot
    li $t6, 1
    beq $t5, $t6, store_x
    li $t9, 'O'     
    j store_char
store_x:
    li $t9, 'X'     
    j store_char
store_dot:
    li $t9, '.'      
store_char:
    # Store character and spaces
    sb $t9, 0($s3)
    addi $s3, $s3, 1
    la $t9, space
    lb $t9, 0($t9)
    sb $t9, 0($s3)
    addi $s3, $s3, 1
    sb $t9, 0($s3)
    addi $s3, $s3, 1
    addi $t1, $t1, 1
    j store_col_loop
store_next_row:
    # Store newline character
    la $t9, newline
    lb $t9, 0($t9)
    sb $t9, 0($s3)
    addi $s3, $s3, 1
    addi $t0, $t0, 1
    j store_row
store_board_end:
    # --- Write result message to file_buffer ---
    move $t0, $s0       # $t0 = result message address
store_message:
    lb $t1, 0($t0)
    beq $t1, 0, write_buffer
    sb $t1, 0($s3)
    addi $s3, $s3, 1
    addi $t0, $t0, 1
    j store_message
write_buffer:
    # Calculate buffer length
    sub $t2, $s3, $s2   # Buffer length = current pointer - base address
	# Write buffer to file
    move $a0, $s1       # File descriptor
    move $a1, $s2       # Buffer address
    move $a2, $t2       # Buffer length
    li $v0, 15
    syscall
	# Close file
    move $a0, $s1
    li $v0, 16
    syscall
	# K?t thúc hàm thành công, tr? v?
    jr $ra

file_open_error:
    # In thông báo l?i ra console
    la $a0, file_err_msg  # T?i ??a ch? thông báo l?i
    li $v0, 4             # Syscall ?? in chu?i
    syscall
	# Tr? v? n?i ?ã g?i hàm (game_over ho?c draw)
    # Ch??ng trình s? ti?p t?c và thoát ? ?ó.
    jr $ra
