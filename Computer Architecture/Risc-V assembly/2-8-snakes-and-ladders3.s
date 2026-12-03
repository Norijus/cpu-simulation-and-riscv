# ============================================================================
# File: 2-8-snakes-and-ladders3.s
# Description: Snakes and Ladders Iteration 3 — full 10x10 board loop (0..99)
#              with 10 random snakes ('S', 83) and 10 ladders ('L', 76), two-die
#              rolls, row-jump movement (-10 for snake, +10 for ladder), and
#              clamping to board bounds [0, 99] until reaching tile 99.
# Key Registers:
#   s9 - Player current position (0..99)
#   s2 - Current two-dice roll total (2..12)
# ============================================================================

.data
welcomeMsg: .string "\nWelcome to snakes and ladders!\n"
diceRollMsg: .string "\nYou rolled ..."
diceRollMsgTwo: .string "Your total roll is: "
ladderMsg: .string "\nWell done! You hit a ladder move up a row!\n"
snakeMsg: .string "\nOh no! You must move down a row.\n"
enterMsg: .string "\nPlease press enter to continue."
goalReachedMsg: .string "\nWell Done!!! You reached the top of the board!"

board: .space 100       # 100 board tiles (0..99)

.text
# MAIN START
li s9, 0                # Start player at tile 0

jal arrayFilling        # Populate `board` with snakes and ladders

addi a7, zero, 4        # Print welcome banner
la a0, welcomeMsg
ecall

mainLoop:
    li t0, 99           # Goal tile index = 99
    beq s9, t0, goalReached

    jal displayArray    # Draw current board and player 'P'
    jal rollDice        # Roll two dice into s2
    jal movePlayer      # Update player position s9 and handle 'S'/'L'

    j mainLoop

goalReached:
    jal displayArray    # Show final board state at tile 99

    li a7, 4            # Print victory message
    la a0, goalReachedMsg
    ecall

    addi a7, zero, 10   # Syscall 10: exit
    ecall
# MAIN END

# ----------------------------------------------------------------------------
# Subroutine: arrayFilling
# Places 10 snakes ('S' = 83) and 10 ladders ('L' = 76) on distinct tiles.
# ----------------------------------------------------------------------------
arrayFilling:
    li t0, 0            # Snake counter = 0

snakeFilling:
    li a7, 42           # Random index in [0, 100)
    li a1, 100
    ecall

    la t1, board
    add t2, t1, a0

    lb t3, 0(t2)        # Retry if tile is already used
    bnez t3, snakeFilling

    li t4, 83           # ASCII 'S' = 83
    sb t4, 0(t2)

    addi t0, t0, 1
    li t5, 10           # 10 snakes total
    blt t0, t5, snakeFilling

    li t0, 0            # Ladder counter = 0

ladderFilling:
    li a7, 42           # Random index in [0, 100)
    li a1, 100
    ecall

    la t1, board
    add t2, t1, a0

    lb t3, 0(t2)        # Retry if tile is already used
    bnez t3, ladderFilling

    li t4, 76           # ASCII 'L' = 76
    sb t4, 0(t2)

    addi t0, t0, 1
    li t5, 10           # 10 ladders total
    blt t0, t5, ladderFilling

    ret

# ----------------------------------------------------------------------------
# Subroutine: displayArray
# Renders the 10x10 board with 'P' (80) at position s9, 'S' (83) for snakes,
# 'L' (76) for ladders, and tile numbers for open tiles.
# ----------------------------------------------------------------------------
displayArray:
    la t0, board
    li t1, 0            # Tile index (0..99)
    li t2, 100          # Board length

    li t4, 10           # Columns per row
    li t5, 0            # Current column index

    addi sp, sp, -16    # Save return address (displayArray calls syscalls)
    sw ra, 12(sp)

loopStarting:
    beq t1, t2, displayDone
    beq t5, t4, resetXaxis
    beq t1, s9, playerPrint

    add t3, t0, t1
    lb t6, 0(t3)

    li s0, 83           # Check for snake ('S')
    beq t6, s0, printCharacter

    li s0, 76           # Check for ladder ('L')
    beq t6, s0, printCharacter

    mv a0, t1           # Print tile number
    li a7, 1
    ecall
    j printSpacer

printCharacter:
    mv a0, t6           # Print 'S' or 'L'
    li a7, 11
    ecall
    j printSpacer

playerPrint:
    li a0, 80           # Print player 'P'
    li a7, 11
    ecall
    j printSpacer

printSpacer:
    li a7, 11           # Print tab character (ASCII 9)
    li a0, 9
    ecall

    addi t1, t1, 1
    addi t5, t5, 1
    j loopStarting

resetXaxis:
    li t5, 0
    li a7, 11           # Print newline (ASCII 10)
    li a0, 10
    ecall
    j loopStarting

displayDone:
    lw ra, 12(sp)
    addi sp, sp, 16
    ret

# ----------------------------------------------------------------------------
# Subroutine: rollDice
# Rolls two 6-sided dice (1..6 each), sums them into s2, and pauses for input.
# ----------------------------------------------------------------------------
rollDice:
    la a0, diceRollMsg
    addi a7, zero, 4
    ecall

    la a0, enterMsg
    addi a7, zero, 4
    ecall

    li a7, 12           # Wait for key press
    ecall

    # Die 1 (1..6)
    li a7, 42
    li a1, 6
    ecall
    addi t0, a0, 1

    # Die 2 (1..6)
    li a7, 42
    li a1, 6
    ecall
    addi t1, a0, 1

    add s2, t0, t1      # Total roll in s2

    la a0, diceRollMsgTwo
    li a7, 4
    ecall

    li a7, 1
    add a0, zero, s2
    ecall

    la a0, enterMsg
    li a7, 4
    ecall

    li a7, 12           # Pause before moving player
    ecall

    li a7, 12           # Extra pause key read
    ecall

    ret

# ----------------------------------------------------------------------------
# Subroutine: movePlayer
# Evaluates destination tile (s9 + s2), applies snake (-10) or ladder (+10)
# row jumps if present, and clamps s9 within [0, 99].
# ----------------------------------------------------------------------------
movePlayer:
    addi sp, sp, -16    # Save return address (movePlayer calls displayArray)
    sw ra, 12(sp)

    add t0, s9, s2      # Candidate next tile index
    li t1, 99

    la t2, board
    add t3, t2, t0      # Candidate tile address in board
    lb t6, 0(t3)        # Read special tile marker (if any)

    li s0, 83           # Snake ('S')
    beq t6, s0, snake

    li s0, 76           # Ladder ('L')
    beq t6, s0, ladder

    # Normal tile: clamp at 99 if roll exceeds top of board
    add t0, s9, s2
    li t1, 99
    bgt t0, t1, aboveBoard

    add s9, s9, s2      # Commit normal move
    j exit

snake:
    add s9, s9, s2      # Move onto snake tile
    jal displayArray    # Show position before row drop

    la a0, snakeMsg
    li a7, 4
    ecall

    la a0, enterMsg
    li a7, 4
    ecall

    li a7, 12           # Pause for user confirmation
    ecall

    li t4, 10           # Move down one row (-10 tiles)
    sub s9, s9, t4

    li t1, 0            # Clamp at bottom of board (0)
    blt s9, t1, belowBoard

    j exit

ladder:
    add s9, s9, s2      # Move onto ladder tile
    jal displayArray    # Show position before row climb

    la a0, ladderMsg
    li a7, 4
    ecall

    la a0, enterMsg
    li a7, 4
    ecall

    li a7, 12           # Pause for user confirmation
    ecall

    li t4, 10           # Move up one row (+10 tiles)
    add s9, s9, t4

    li t1, 99           # Clamp at top of board (99)
    bgt s9, t1, aboveBoard

    j exit

aboveBoard:
    addi s9, zero, 99   # Clamp position to max tile 99
    j exit

belowBoard:
    li s9, 0            # Clamp position to min tile 0
    j exit

exit:
    lw ra, 12(sp)
    addi sp, sp, 16
    ret