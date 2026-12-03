# ============================================================================
# File: 2-6-countdown-loop_2.s
# Description: Reads two numbers, orders them so s0 >= s1, prints `s0,s1`, and
#              counts down s0 by 1 in a loop until s0 reaches s1, printing
#              each value followed by a space.
# Registers:
#   s0 - Current countdown value (starts at max input)
#   s1 - Lower bound target (min input)
#   s2 - Temporary swap register
#   t1 - Loop condition flag (1 while s0 > s1)
# ============================================================================

.data
numberOneMsg: .string "Please enter your first number for sorting.\n"
numberTwoMsg: .string "Please enter your second number for sorting.\n"
sortedMsg: .string "The order is: "

.text
# Prompt and read first number into s0
addi a7, zero, 4        # Syscall 4: print string
la a0, numberOneMsg
ecall

addi a7, zero, 5        # Syscall 5: read integer
ecall
add s0, zero, a0

# Prompt and read second number into s1
addi a7, zero, 4
la a0, numberTwoMsg
ecall

addi a7, zero, 5
ecall
add s1, zero, a0

# Ensure s0 >= s1 so countdown starts from the higher number
sgt t1, s0, s1
bnez t1, sorted

# Swap s0 and s1 using s2
add s2, zero, s0
add s0, zero, s1
add s1, zero, s2

sorted:
    # Print `s0,s1` followed by a newline
    addi a7, zero, 4
    la a0, sortedMsg
    ecall

    addi a7, zero, 1    # Syscall 1: print integer
    add a0, zero, s0
    ecall

    addi a7, zero, 11   # Syscall 11: print char
    li a0, ','
    ecall

    addi a7, zero, 1
    add a0, zero, s1
    ecall

    addi a7, zero, 11
    li a0, 10           # ASCII 10 = '\n'
    ecall

# Countdown loop: print s0, decrement by 1, repeat while s0 > s1
loop:
    jal Output          # Print current s0 + ' '
    addi s0, s0, -1     # Decrement countdown counter

    sgt t1, s0, s1      # Continue while s0 > s1
    bnez t1, loop

loopdone:
    # Print the final value of s0 (equal to s1) and a trailing space
    jal Output

    # Exit program
    addi a7, zero, 10   # Syscall 10: exit
    ecall

# ----------------------------------------------------------------------------
# Subroutine: Output
# Prints current value of `s0` followed by an ASCII space (' ').
# ----------------------------------------------------------------------------
Output:
    addi a7, zero, 1    # Syscall 1: print integer
    add a0, zero, s0
    ecall

    addi a7, zero, 11   # Syscall 11: print char
    li a0, ' '
    ecall

    ret