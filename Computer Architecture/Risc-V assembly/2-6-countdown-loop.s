.data 

  

numberOneMsg: .string "Please enter your first number for sorting.\n" 

numberTwoMsg: .string "Please enter your second number for sorting.\n" 

sortedMsg: .string "The order is: " 

  

.text 

  

#Output first message  

addi a7, zero, 4 

la a0,numberOneMsg 

ecall 

  

#Store first value 

addi a7, zero, 5 

ecall 

add s0, zero, a0 

  

  

#Output second message 

addi a7, zero, 4 

la a0,numberTwoMsg 

ecall 

  

#Store second value 

addi a7, zero, 5 

ecall 

add s1, zero, a0 

  

#Check if sorted already. 

sgt t1, s0, s1 

bnez t1, sorted 

  

#If not sort the values s0 and s1 

add s2, zero, s0 

add s0, zero, s1 

add s1, zero, s2 

  

#Branches to sorted if t1 != 1 

sorted: 

  

#output sorting message 

addi a7, zero, 4 

la a0, sortedMsg 

ecall 

  

#output values from s0 and s1. 

#input first value to a0 

addi a7, zero, 1 

add a0, zero, s0 

ecall 

  

#ouput seperator 

addi a7, zero, 11 

li a0,',' 

ecall 

  

#output second value to a0 

addi a7, zero, 1 

add a0, zero, s1 

ecall 

  

# outputs a newline. 

addi a7, zero, 11 

li a0, 10 

ecall 

  

  

loop: 

jal Output 

addi s0, s0, -1 

  

sgt t1, s0, s1 

bnez t1, loop 

  

loopdone: 

  

# outputs s0 and a whitespace char. 

jal Output 

  

  

#END PROGRAM CALL 

addi a7, zero, 10 

ecall 

  

Output: 

  

# outputs s0 to Run I/O 

addi a7, zero, 1 

add a0, zero, s0 

ecall 

  

# outputs whitespace char. 

addi a7, zero, 11 

li a0, ' ' 

ecall 

  

  

ret