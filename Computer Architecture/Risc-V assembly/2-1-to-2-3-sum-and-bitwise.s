# ============================================================================
# File: 2-1-to-2-3-sum-and-bitwise_2.s
# Description: Reads two integers via RARS syscalls and prints their sum,
#              bitwise OR, and bitwise NAND (~(a & b)).
# Registers:
#   s0 - First input integer
#   s1 - Second input integer
#   s2 - Sum (s0 + s1)
#   s3 - Bitwise OR (s0 | s1)
#   s4 - Bitwise NAND (~(s0 & s1))
# ============================================================================

.data
enterMsg1: .string "Please use the last four digits of your student id as two 2-digit numbers \n"
enterMsg2: .string "Enter a two digit number\n"
enterMsg3: .string "Enter next number \n"
totalMsg: .string "The total is: "
bitwiseOrMsg: .string "\nBitwise Or: "
bitwiseNANDMsg: .string "\nBitwise NAND: "

.text
# Print initial guidance and prompt for the first number
addi a7, zero, 4        # Syscall 4: print string
la a0, enterMsg1
ecall

addi a7, zero, 4        # Syscall 4: print string
la a0, enterMsg2
ecall

# Read first integer into s0
addi a7, zero, 5        # Syscall 5: read integer into a0
ecall
add s0, zero, a0        # s0 = first input

# Prompt for and read second integer into s1
addi a7, zero, 4        # Syscall 4: print string
la a0, enterMsg3
ecall

addi a7, zero, 5        # Syscall 5: read integer into a0
ecall
add s1, zero, a0        # s1 = second input

# Compute arithmetic sum, bitwise OR, and bitwise NAND
add s2, s0, s1          # s2 = s0 + s1
or s3, s0, s1           # s3 = s0 | s1
and s4, s0, s1          # s4 = s0 & s1
not s4, s4              # s4 = ~(s0 & s1) (bitwise NAND)

# Print total
addi a7, zero, 4        # Syscall 4: print string
la a0, totalMsg
ecall
mv a1, s2               # Keep sum in a1 as a working copy

addi a7, zero, 1        # Syscall 1: print integer
add a0, zero, s2
ecall

# Print bitwise OR
addi a7, zero, 4
la a0, bitwiseOrMsg
ecall

addi a7, zero, 1
add a0, zero, s3
ecall

# Print bitwise NAND
addi a7, zero, 4
la a0, bitwiseNANDMsg
ecall

addi a7, zero, 1
add a0, zero, s4
ecall

# Exit program
addi a7, zero, 10       # Syscall 10: exit
ecall