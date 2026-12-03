# ============================================================================
# File: 2-7-arrays_2.s
# Description: Reads two numbers, sorts them descending (s2 >= s3), fills a
#              32-bit word array at 0x10010080 from s2 down to s3, and prints
#              the stored elements separated by spaces.
# Registers:
#   s0 - Base address of word array (0x10010080)
#   s1 - Current array index (0..t2)
#   s2 - Current descending value written into array[s1]
#   s3 - Lower bound value
#   s4 - Temporary swap register
#   t0 - Byte offset / element address (array + s1 * 4)
#   t1 - Comparison flag
#   t2 - Maximum index offset (s2 - s3)
# ============================================================================

.data
numberOneMsg: .string "Please enter your first number for sorting.\n"
numberTwoMsg: .string "Please enter your second number for sorting.\n"
sortedMsg: .string "The order is: "

.text
# Prompt and read first value into s2
addi a7, zero, 4        # Syscall 4: print string
la a0, numberOneMsg
ecall

addi a7, zero, 5        # Syscall 5: read integer
ecall
add s2, zero, a0

# Prompt and read second value into s3
addi a7, zero, 4
la a0, numberTwoMsg
ecall

addi a7, zero, 5
ecall
add s3, zero, a0

# Ensure s2 >= s3
sgt t1, s2, s3
bnez t1, sorted

# Swap s2 and s3 using s4
add s4, zero, s2
add s2, zero, s3
add s3, zero, s4

sorted:
    # Print `s2,s3` and newline
    addi a7, zero, 4
    la a0, sortedMsg
    ecall

    addi a7, zero, 1
    add a0, zero, s2
    ecall

    addi a7, zero, 11
    li a0, ','
    ecall

    addi a7, zero, 1
    add a0, zero, s3
    ecall

    addi a7, zero, 11
    li a0, 10           # ASCII 10 = '\n'
    ecall

# Initialize array base address (0x10010080), index s1 = 0, and max index t2 = s2 - s3
lui s0, 0x10010         # Upper 20 bits of 0x10010080
ori s0, s0, 0x080       # Lower 12 bits -> s0 = 0x10010080
addi s1, zero, 0        # i = 0
sub t2, s2, s3          # Number of steps from s2 down to s3

# Populate array[i] = s2, decrementing s2 and incrementing i
loop:
    bgt s1, t2, loopdone
    slli t0, s1, 2      # Byte offset = i * 4 (32-bit word size)
    add t0, t0, s0      # Address of array[i]
    sw s2, 0(t0)        # Store 32-bit word into array[i]
    addi s2, s2, -1     # Next smaller value
    addi s1, s1, 1      # i++
    j loop

loopdone:
    # Reset index and working offset before reading back
    addi s1, zero, 0
    addi t0, zero, 0

# Read back and print each element in the array
Output:
    bgt s1, t2, finished
    slli t0, s1, 2      # Byte offset = i * 4
    add t0, t0, s0      # Address of array[i]

    addi a7, zero, 1    # Syscall 1: print integer
    lb a0, 0(t0)        # Note: loads 8-bit signed byte (use `lw` for full 32-bit words)
    ecall

    addi a7, zero, 11   # Syscall 11: print char
    li a0, ' '
    ecall

    addi s1, s1, 1      # i++
    j Output

finished:
    # Exit program
    addi a7, zero, 10   # Syscall 10: exit
    ecall