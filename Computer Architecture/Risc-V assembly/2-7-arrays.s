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

add s2, zero, a0 

  

  

#Output second message 

addi a7, zero, 4 

la a0,numberTwoMsg 

ecall 

  

#Store second value 

addi a7, zero, 5 

ecall 

add s3, zero, a0 

  

#Check if sorted already. 

sgt t1, s2, s3 

bnez t1, sorted 

  

#If not sort the values s0 and s1 

add s4, zero, s2 

add s2, zero, s3 

add s3, zero, s4 

  

#Branches to sorted if t1 != 1 

sorted: 

  

#output sorting message 

addi a7, zero, 4 

la a0, sortedMsg 

ecall 

  

#output values from s0 and s1. 

#input first value to a0 

addi a7, zero, 1 

add a0, zero, s2 

ecall 

  

#ouput seperator 

addi a7, zero, 11 

li a0,',' 

ecall 

  

#output second value to a0 

addi a7, zero, 1 

add a0, zero, s3 

ecall 

  

# outputs a newline. 

addi a7, zero, 11 

li a0, 10 

ecall 

  

#Initialise array 

lui s0, 0x10010 # start address of array 

ori s0, s0, 0x080  

addi s1, zero, 0 # start of index of the array which is 0 

sub t2, s2, s3 # End of the index for the array 

  

loop: 

  

bgt s1, t2, loopdone # Checks if the start of the index array is greater than end of index of the array. 

slli t0, s1, 2 # multiplys s1 by 2 to find the next array location as the array locations are in 4 bytes. 

add t0, t0, s0 # Address of the array[i]. 

sw s2, 0(t0) #Adds value from s2 to value in address t0 

addi s2, s2, -1 # Takes away 1 from t2 value. 

addi s1, s1, 1 # Adds to the array index. 

j loop # Loops back to loop: 

  

  

loopdone: 

  

#resets starting index to 0 and address. 

addi s1, zero, 0 

addi t0, zero, 0 

  

Output: 

  

bgt s1, t2, finished # Checks if the start of the index array is greater than end of index of the array. 

slli t0, s1, 2 # multiplys s1 by 2 to find the next array location as the array locations are in bytes. 

add t0, t0, s0 # Address of the array[i]. 

  

#outputs the array[i] value. 

addi a7, zero, 1 

lb a0, 0(t0) 

ecall 

  

#ouput seperator 

addi a7, zero, 11 

li a0,' ' 

ecall 

  

#Increments i (s1) 

addi s1, s1, 1 # Adds to the array index. 

  

j Output 

  

finished: 

  

#END PROGRAM CALL 

addi a7, zero, 10 

ecall