.data 

  

enterMsg1: .string "Please use the last four digits of your student id as two 2-digit numbers \n" 

enterMsg2: .string "Enter a two digit number\n" 

enterMsg3: .string "Enter next number \n" 

totalMsg: .string "The total is: " 

bitwiseOrMsg: .string "\nBitwise Or: " 

bitwiseNANDMsg: .string "\nBitwise NAND: " 

 

.text 

  

# output the first instruction text to the console 

addi a7, zero, 4 

la a0, enterMsg1 

ecall 

  

# output the second instruction text to the console 

addi a7, zero, 4 

la a0, enterMsg2 

ecall 

  

# read an integer from keyboard input and store in s0 

addi a7, zero, 5 

ecall 

add s0, zero, a0 

  

  

# output the text asking for the next number to the console 

# then receive the input and store in s1 

  

addi a7, zero, 4 

la a0, enterMsg3 

ecall 

  

addi a7, zero, 5 

ecall 

add s1, zero, a0 

  

## add the two values together and store in s2 

## 

add s2, s0, s1 

  

or s3, s0, s1 

  

and s4, s0, s1 

not s4, s4 

  

# set up a0 and a1 

la a0, totalMsg 

mv a1, s2 

  

# call subroutine 

jal outMsgANDNumber 

  

# set up a0 and a1 

la a0, bitwiseOrMsg 

mv a1, s3 

  

# call subroutine 

jal outMsgANDNumber 

  

# set up a0 and a1 

la a0, bitwiseNANDMsg 

mv a1, s4 

  

# call subroutine 

jal outMsgANDNumber 

  

addi a7, zero, 10 

ecall 

  

  

# define the subroutine 

outMsgANDNumber: 

  

# output message 

li a7, 4 

ecall 

  

# output number 

mv a0, a1 

li a7, 1 

ecall 

  

ret 