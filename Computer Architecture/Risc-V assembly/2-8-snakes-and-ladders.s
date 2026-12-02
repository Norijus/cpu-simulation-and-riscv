.data 

  

welcomeMsg: .string "\nWelcome to snakes and ladders!\n" 

diceRollMsg: .string "\nYou rolled ..." 

diceRollMsgTwo: .string "Your total roll is: " 

ladderMsg: .string "\nWell done! You hit a ladder move up a row!\n" 

snakeMsg: .string "\nOh no! You must move down a row.\n" 

enterMsg: .string "\nPlease press enter to continue." 

goalReachedMsg: .string "\nWell Done!!! You reached the top of the board!" 

  

board: .space 100 #Array of 100 segments. 

.text 

#MAIN START 

li s9, 0 #Location of the player which will increment. 

  

jal arrayFilling 

  

addi a7, zero, 4 

la a0, welcomeMsg 

ecall   

   

mainLoop: 

   

li t0 , 99   

beq s9, t0, goalReached 

    

jal displayArray  

jal rollDice 

jal movePlayer 

  

j mainLoop 

  

goalReached: 

  

jal displayArray  

  

#Outputs goal reached msg to the Run I/O 

li a7, 4 

la a0, goalReachedMsg 

ecall 

  

addi a7, zero, 10  

ecall  

  

#MAIN END 

  

arrayFilling: 

  

li t0, 0 #counter for snakes. 

  

snakeFilling: 

  

#Generates random number between 0-100 (100 being exclusive) 

li a7, 42  

li a1, 100 

ecall 

  

#Gets the current address depending on what random number is generated. 

la t1, board 

add t2, t1, a0 

  

#This checks if the array slot is full since the array only holds the special tiles. (Snakes and ladders) 

lb t3, 0(t2) 

bnez t3, snakeFilling 

  

#Stores the ASCII value of S (83) to the array. 

li t4, 83 

sb t4, 0(t2) 

  

#Adds to the snake counter and then checks if the counter has reached 5. 

addi t0, t0, 1 

li t5, 10 

blt t0, t5, snakeFilling 

  

#Counter for the ladders 

li t0, 0 

  

#Next code repeats the same as the snakes apart from the ASCII value L being 76. 

ladderFilling: 

  

li a7, 42 

li a1, 100 

ecall 

  

la t1, board 

add t2, t1, a0 

  

lb t3, 0(t2) 

bnez t3, ladderFilling 

  

li t4, 76 

sb t4, 0(t2) 

  

addi t0, t0, 1 

li t5, 10 

blt t0, t5, ladderFilling 

  

ret 

  

displayArray: 

  

la t0, board 

li t1, 0 

li t2, 100 

  

#t3 is storing the address of current index 

  

li t4, 10 

li t5, 0 

  

addi sp, sp, -16 #Pushes the stack frame. 16 bytes.  

sw ra, 12(sp) #Loads the current ra for this subroutine. 

  

loopStarting: 

  

beq t1, t2, displayDone #Checks if the array has been displayed. 

beq t5, t4, resetXaxis #Checks when IO needs to create a newline for the array display. 

beq t1, s9, playerPrint #Prints the player if the players position s9 is the same as the index counter. 

  

#loads the current array value 

add t3, t0, t1 

lb t6, 0(t3) 

  

#Checks if the value is zero or not. If zero then it will branch to printCharacter to print a character since the array is full of zeros or ladders/snakes ACSII value. 

li s0, 83 

beq t6, s0, printCharacter 

  

li s0, 76 

beq t6, s0, printCharacter 

  

#Output the number if none of the branches branched out. 

mv a0, t1 

li a7, 1 

ecall 

  

j printSpacer 

  

printCharacter: 

  

mv a0, t6 

li a7, 11 

ecall 

  

j printSpacer 

  

playerPrint: 

  

li a0, 80 

li a7, 11 

ecall 

j printSpacer 

  

printSpacer: 

  

#Output spacer 

li a7, 11 

li a0, 9 

ecall 

  

#Increment 

addi t1, t1, 1 

addi t5, t5, 1 

  

j loopStarting 

  

resetXaxis: 

  

li t5, 0 

  

#print newline 

li a7, 11 

li a0, 10 

ecall 

  

j loopStarting 

  

displayDone: 

  

lw ra, 12(sp) #Loads the value on the stack to ra which it should return to.  

addi sp, sp, 16 #Removes the 16 bytes that was reservered.  

  

ret 

  

rollDice: 

  

#Prints out rolling message 

la a0, diceRollMsg 

addi a7, zero, 4 

ecall 

  

#output enterMsg 

la a0, enterMsg  

addi a7, zero, 4 

ecall 

  

#Pause code 

li a7, 12 

ecall 

  

#Die 1. 

li a7, 42 

li a1, 6 

ecall 

  

addi t0, a0, 1 

  

#Die 2 

li a7, 42 

li a1, 6 

ecall 

  

addi t1, a0, 1 

  

#Die total 

  

add s2, t0, t1 

  

#Output roll dice 2 message 

la a0, diceRollMsgTwo 

li a7, 4 

ecall 

  

#0utput rolled dice number 

li a7, 1 

add a0, zero, s2 

ecall 

  

#output enterMsg 

la a0, enterMsg  

addi a7, zero, 4 

ecall 

  

#Pause code 

li a7, 12 

ecall 

  

#Pause code 

li a7, 12 

ecall 

  

ret 

  

movePlayer: 

  

#Stores the ra value on to the stack. 

addi sp, sp, -16 #Pushes the stack frame. 16 bytes.  

sw ra, 12(sp) #Loads the current ra for this subroutine.  

  

  

#Checks if the current move will move the player off the board (99). 

add t0 , s9, s2 

li t1, 99 

  

la t2, board 

#Adds the current array value to t6. 

add t3, t2, t0 

lb t6, 0(t3) 

  

li s0, 83 

beq t6, s0, snake 

  

li s0, 76 

beq t6, s0, ladder 

  

  

#Checks if the current move will move the player off the board (99). 

add t0 , s9, s2 

li t1, 99 

bgt t0, t1, aboveBoard 

  

add s9, s9, s2 

  

j exit 

  

snake: 

  

#New position 

add s9, s9, s2 

  

#output array 

  

jal displayArray 

  

#Message output 

la a0, snakeMsg 

li a7, 4 

ecall 

  

#Output enter message. 

la a0, enterMsg 

li a7, 4 

ecall 

  

#Pause code 

li a7, 12 

ecall 

  

#Takes away a row from the player position 

li t4 , 10 

sub s9, s9 , t4 

  

li t1, 0 

blt s9, t1, belowBoard 

  

j exit 

  

ladder: 

  

#New position 

add s9, s9, s2 

  

#output array 

  

jal displayArray 

  

#Message output 

la a0, ladderMsg 

li a7, 4 

ecall 

  

#Output enter message. 

la a0, enterMsg 

li a7, 4 

ecall 

  

#Pause code 

li a7, 12 

ecall 

  

#Adds a row to player position 

li t4 , 10 

add s9, s9 , t4 

  

li t1, 99 

bgt s9, t1, aboveBoard 

  

j exit 

  

aboveBoard: 

  

#This sets the players position to 99 since its the top of the board. 

addi s9, zero, 99 

  

j exit 

  

belowBoard: 

  

#This sets the players position to 0 since its the lowest position of the board. 

li s9, 0 

  

j exit 

  

exit: 

  

lw ra, 12(sp) #Loads the value on the stack to ra which it should return to.  

addi sp, sp, 16 #Removes the 16 bytes that was reservered. 

  

ret 