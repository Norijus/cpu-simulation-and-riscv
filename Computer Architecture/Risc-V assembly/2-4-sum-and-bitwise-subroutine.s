# ============================================================================
# File: 2-4-sum-and-bitwise-subroutine_2.s
# Description: Reads two integers, computes sum, bitwise OR, and bitwise NAND,
#              and prints each result using a reusable `outMsgANDNumber` routine.
# Registers:
#   s0 - First input integer
#   s1 - Second input integer
#   s2 - Sum (s0 + s1)
#   s3 - Bitwise OR (s0 | s1)
#   s4 - Bitwise NAND (~(s0 & s1))
#   a0 - String address (caller) / integer to print (inside subroutine)
#   a1 - Integer value passed to `outMsgANDNumber`
# ============================================================================

.data
enterMsg1: .string "Please use the last four digits of your student id as two 2-digit numbers \n"
enterMsg2: .string "Enter a two digit number\n"
enterMsg3: .string "Enter next number \n"
totalMsg: .string "The total is: "
bitwiseOrMsg: .string "\nBitwise Or: "
bitwiseNANDMsg: .string "\nBitwise NAND: "

.text
# Print instructions and read first integer into s0
addi a7, zero, 4        # Syscall 4: print string
la a0, enterMsg1
ecall

addi a7, zero, 4
la a0, enterMsg2
ecall

addi a7, zero, 5        # Syscall 5: read integer
ecall
add s0, zero, a0

# Prompt for and read second integer into s1
addi a7, zero, 4
la a0, enterMsg3
ecall

addi a7, zero, 5
ecall
add s1, zero, a0

# Compute sum, bitwise OR, and bitwise NAND
add s2, s0, s1          # s2 = s0 + s1
or s3, s0, s1           # s3 = s0 | s1
and s4, s0, s1          # s4 = s0 & s1
not s4, s4              # s4 = ~(s0 & s1)

# Print total via subroutine (a0 = message pointer, a1 = value)
la a0, totalMsg
mv a1, s2
jal outMsgANDNumber

# Print bitwise OR via subroutine
la a0, bitwiseOrMsg
mv a1, s3
jal outMsgANDNumber

# Print bitwise NAND via subroutine
la a0, bitwiseNANDMsg
mv a1, s4
jal outMsgANDNumber

# Exit program
addi a7, zero, 10       # Syscall 10: exit
ecall

# ----------------------------------------------------------------------------
# Subroutine: outMsgANDNumber
# Inputs:
#   a0 - Address of null-terminated label string
#   a1 - Integer value to display after the label
# Note: Leaf routine; `jal` sets `ra` and `ret` returns to caller.
# ----------------------------------------------------------------------------
outMsgANDNumber:
    li a7, 4            # Syscall 4: print string in a0
    ecall

    mv a0, a1           # Move numeric argument into a0 for printing
    li a7, 1            # Syscall 1: print integer
    ecall

    ret