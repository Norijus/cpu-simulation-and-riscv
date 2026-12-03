# ============================================================================
# File: 2-5-swapping-numbers-xor-alt_2.s
# Description: Reads two numbers, sorts them descending (s0 >= s1) using an
#              in-place three-XOR swap without a temporary register, and prints
#              the result as `s0,s1`.
# Registers:
#   s0 - First value (larger after sorting)
#   s1 - Second value (smaller after sorting)
#   t1 - Comparison flag (1 if s0 > s1, else 0)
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

# Skip swap if s0 is already greater than s1
sgt t1, s0, s1          # t1 = (s0 > s1) ? 1 : 0
bnez t1, sorted

# In-place swap of s0 and s1 using three XOR operations
Xor s0, s0, s1          # s0 = s0 ^ s1
Xor s1, s0, s1          # s1 = (s0 ^ s1) ^ s1 = original s0
Xor s0, s0, s1          # s0 = (s0 ^ s1) ^ original s0 = original s1

sorted:
    # Print header message
    addi a7, zero, 4
    la a0, sortedMsg
    ecall

    # Print s0
    addi a7, zero, 1    # Syscall 1: print integer
    add a0, zero, s0
    ecall

    # Print comma separator
    addi a7, zero, 11   # Syscall 11: print char
    li a0, ','
    ecall

    # Print s1
    addi a7, zero, 1
    add a0, zero, s1
    ecall

    # Exit program
    addi a7, zero, 10   # Syscall 10: exit
    ecall