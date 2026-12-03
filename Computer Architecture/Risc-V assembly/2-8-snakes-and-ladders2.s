# ============================================================================
# File: 2-8-snakes-and-ladders2.s
# Description: Snakes and Ladders Iteration 2 — populates a 100-byte `board`
#              buffer with snakes ('S', 83) and ladders ('L', 76), prints the
#              welcome banner and 10x10 board with player 'P' (80) at s9, and
#              runs a dice-roll demo (`rollDice`) before exiting.
# ============================================================================

.data
welcomeMsg: .string "\nWelcome to snakes and ladders!\n"
diceRollMsg: .string "\nYou rolled ..."
diceRollMsgTwo: .string "Your total roll is: "
ladderMsg: .string "Well done! You hit a ladder move up a row!"
snakeMsg: .string "Oh no! You must move down a row."
enterMsg: .string "\nPlease press enter to continue."
goalReachedMsg: .string "\nWell Done!!! You reached the top of the board!"

board: .space 100       # 10x10 board (indices 0..99; 0 = normal tile)

.text
# MAIN START
li s9, 0                # Player starting position = tile 0

jal arrayFilling        # Populate `board` with snakes ('S') and ladders ('L')

addi a7, zero, 4        # Syscall 4: print welcome message
la a0, welcomeMsg
ecall

jal displayArray        # Render 10x10 board state to Run I/O

jal rollDice            # Demonstrate rolling two 6-sided dice

addi a7, zero, 10       # Syscall 10: exit
ecall
# MAIN END

# ----------------------------------------------------------------------------
# Subroutine: arrayFilling
# Places 5 snakes ('S' = 83) and 5 ladders ('L' = 76) in empty board slots.
# ----------------------------------------------------------------------------
arrayFilling:
    li t0, 0            # Snake counter = 0

snakeFilling:
    li a7, 42           # Syscall 42: random integer in [0, 100)
    li a1, 100
    ecall

    la t1, board
    add t2, t1, a0      # Address of board[random_tile]

    lb t3, 0(t2)        # Check if tile is already occupied
    bnez t3, snakeFilling

    li t4, 83           # ASCII 'S' = 83
    sb t4, 0(t2)

    addi t0, t0, 1      # snake_count++
    li t5, 5            # Target count = 5
    blt t0, t5, snakeFilling

    li t0, 0            # Reset counter for ladders

ladderFilling:
    li a7, 42           # Syscall 42: random integer in [0, 100)
    li a1, 100
    ecall

    la t1, board
    add t2, t1, a0      # Address of board[random_tile]

    lb t3, 0(t2)        # Retry if slot already holds a snake or ladder
    bnez t3, ladderFilling

    li t4, 76           # ASCII 'L' = 76
    sb t4, 0(t2)

    addi t0, t0, 1      # ladder_count++
    li t5, 5            # Target count = 5
    blt t0, t5, ladderFilling

    ret

# ----------------------------------------------------------------------------
# Subroutine: displayArray
# Prints `board` as a 10x10 tab-separated grid; shows 'P' (80) at player s9,
# 'S'/'L' for special tiles, or the tile index for normal tiles.
# ----------------------------------------------------------------------------
displayArray:
    la t0, board        # Base address of board
    li t1, 0            # Current tile index (0..99)
    li t2, 100          # Total tiles

    li t4, 10           # Row width (10 columns)
    li t5, 0            # Column counter in current row

loopStarting:
    beq t1, t2, displayDone
    beq t5, t4, resetXaxis  # Wrap to next line after 10 columns
    beq t1, s9, playerPrint # Draw player token 'P' at position s9

    add t3, t0, t1      # Address of board[t1]
    lb t6, 0(t3)        # Load tile byte

    li s0, 83           # Check if tile is snake ('S')
    beq t6, s0, printCharacter

    li s0, 76           # Check if tile is ladder ('L')
    beq t6, s0, printCharacter

    mv a0, t1           # Normal tile: print tile index
    li a7, 1
    ecall
    j printSpacer

printCharacter:
    mv a0, t6           # Special tile: print 'S' or 'L'
    li a7, 11
    ecall
    j printSpacer

playerPrint:
    li a0, 80           # ASCII 'P' = 80
    li a7, 11
    ecall
    j printSpacer

printSpacer:
    li a7, 11           # Syscall 11: print tab separator (ASCII 9)
    li a0, 9
    ecall

    addi t1, t1, 1      # Next tile index
    addi t5, t5, 1      # Next column
    j loopStarting

resetXaxis:
    li t5, 0            # Reset column counter
    li a7, 11           # Print newline (ASCII 10)
    li a0, 10
    ecall
    j loopStarting

displayDone:
    ret

# ----------------------------------------------------------------------------
# Subroutine: rollDice
# Pauses for user input, rolls two 1..6 dice via syscall 42, stores the sum
# in s2, prints the total, and waits again before returning.
# ----------------------------------------------------------------------------
rollDice:
    la a0, diceRollMsg
    addi a7, zero, 4
    ecall

    la a0, enterMsg
    addi a7, zero, 4
    ecall

    li a7, 12           # Syscall 12: read character (pause)
    ecall

    # Roll die 1 -> t0 in [1, 6]
    li a7, 42
    li a1, 6
    ecall
    addi t0, a0, 1

    # Roll die 2 -> t1 in [1, 6]
    li a7, 42
    li a1, 6
    ecall
    addi t1, a0, 1

    # Combined dice roll in s2
    add s2, t0, t1

    la a0, diceRollMsgTwo
    li a7, 4
    ecall

    li a7, 1            # Print total roll
    add a0, zero, s2
    ecall

    la a0, enterMsg
    li a7, 4
    ecall

    li a7, 12           # Pause before continuing
    ecall

    ret