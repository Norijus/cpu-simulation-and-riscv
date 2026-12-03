# ============================================================================
# File: 2-8-snakes-and-ladders1.s
# Description: Snakes and Ladders Iteration 1 — initializes a 100-element
#              word array at 0x10010080 with indices 0..99, places snake ('S',
#              ASCII 83) and ladder ('L', ASCII 76) markers at random slots, and
#              prints the welcome message.
# ============================================================================

.data
welcomeMsg: .string "Welcome to snakes and ladders!"
diceRollMsg: .string "You rolled ... "
ladderMsg: .string "Well done! You hit a ladder move up a row!"
snakeMsg: .string "Oh no! You must move down a row."

.text
# MAIN START
jal initialiseArray     # Populate board array and place random snakes/ladders

addi a7, zero, 4        # Syscall 4: print string
la a0, welcomeMsg
ecall

# END
addi a7, zero, 10       # Syscall 10: exit
ecall
# MAIN END

# ----------------------------------------------------------------------------
# Subroutine: initialiseArray
# Sets up base address (0x10010080) and bounds (0..99), then calls fillArray.
# ----------------------------------------------------------------------------
initialiseArray:
    addi sp, sp, -16    # Allocate stack frame
    sw ra, 12(sp)       # Save return address

    lui s0, 0x10010     # Base address = 0x10010080
    ori s0, s0, 0x080
    addi s1, zero, 0    # Start index = 0
    addi t2, zero, 99   # End index = 99 (100 elements)

    jal fillArray

    lw ra, 12(sp)       # Restore return address
    addi sp, sp, 16     # Deallocate stack frame
    ret

# ----------------------------------------------------------------------------
# Subroutine: fillArray
# Writes sequential indices 0..99 into the word array, then places snakes.
# ----------------------------------------------------------------------------
fillArray:
    addi sp, sp, -16
    sw ra, 12(sp)

loopStart:
    bgt s1, t2, returnBack
    slli t0, s1, 2      # Byte offset = index * 4
    add t0, t0, s0      # Address of array[index]
    sw s1, 0(t0)        # Store index value
    addi s1, s1, 1      # index++
    j loopStart

returnBack:
    addi s3, zero, 10   # Target count of snakes (10)
    jal fillArrayWithSnakes

    lw ra, 12(sp)
    addi sp, sp, 16
    ret

# ----------------------------------------------------------------------------
# Subroutine: fillArrayWithSnakes
# Randomly picks indices in [0, 99) via syscall 42 and writes 'S' (83).
# ----------------------------------------------------------------------------
fillArrayWithSnakes:
    addi sp, sp, -16
    sw ra, 12(sp)

Start:
    bge t1, s3, return  # Stop once t1 reaches snake count (s3)
    li a7, 42           # Syscall 42: random int in [0, a1)
    li a1, 99           # Upper bound (exclusive)
    ecall

    addi s4, zero, 83   # ASCII 'S' = 83

    # Recompute base address/bounds and write 'S' at random index a0
    lui s0, 0x10010
    ori s0, s0, 0x080
    addi s1, zero, 0
    addi t2, zero, 99

    slli t0, a0, 2      # Byte offset = random_index * 4
    add t0, t0, s0
    sb s4, 0(t0)        # Store 'S' byte at computed address

    addi t1, t1, 1      # Increment placed snake counter
    j Start

return:
    addi t1, zero, 0    # Reset counter before placing ladders
    jal fillWithLadders

    lw ra, 12(sp)
    addi sp, sp, 16
    ret

# ----------------------------------------------------------------------------
# Subroutine: fillWithLadders
# Randomly picks indices in [0, 99) and writes 'L' (76) if not matching s5.
# ----------------------------------------------------------------------------
fillWithLadders:
    addi sp, sp, -16
    sw ra, 12(sp)

loopingStart:
    bge t1, s3, back    # Stop once t1 reaches target count (s3)
    li a7, 42           # Syscall 42: random int in [0, a1)
    li a1, 99
    ecall

    addi s4, zero, 76   # ASCII 'L' = 76

    lui s0, 0x10010
    ori s0, s0, 0x080
    addi s1, zero, 0
    addi t2, zero, 99

    slli t0, a0, 2
    add t0, t0, s0

    lw s6, 0(t0)
    beq s6, s5, snakeInPlace
    sb s4, 0(t0)        # Store 'L' byte

    addi t1, t1, 1      # Increment placed ladder counter
    j loopingStart

snakeInPlace:
    j loopingStart

back:
    lw ra, 12(sp)
    addi sp, sp, 16
    ret