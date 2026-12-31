.include "string.asm"
.globl main

.data
	msg_welcome: .asciiz "Welcome to the test program for the functions in string.asm, made by Pedro Figueira"
	input1: .space 16
	input2: .space 16
	n: .word 3
	msg_menu: .asciiz "\n[0] - Exit\n[1] - strlen\n[2] - strcmp\n[3] - strcat\n[4] - strncat\n[5] - strncpy\n--> "
	msg_prompt1: .asciiz "Enter string 1: "
	msg_prompt2: .asciiz "Enter string 2: "
	msg_prompt_n: .asciiz "Enter n: "
	newline: .asciiz "\n"
	
.text
	main:
	li $v0, 4
	la $a0, msg_welcome
	syscall
		
	loop_main:
		#print a line break
		li $v0, 4
		la $a0, newline
		syscall
	
		#print the option list
		li $v0, 4
		la $a0, msg_menu
		syscall
		
		#read an integer (into $v0)
		li $v0, 5
		syscall
		addi $s0, $v0, 0 #s0 holds the integer read
	
		addi $s1, $0, 1 #start the option counter (at 1)
		beq $s0, $0, exit #if input == 0, exit
		beq $s1, $s0, call_strlen
		addi $s1, $s1, 1 #counter++
		beq $s1, $s0, call_strcmp
		addi $s1, $s1, 1
		beq $s1, $s0, call_strcat
		addi $s1, $s1, 1
		beq $s1, $s0, call_strncat
		addi $s1, $s1, 1
		beq $s1, $s0, call_strncpy
	
	call_strlen:

		#print the prompt for the string
		li $v0, 4
		la $a0, msg_prompt1
		syscall
		
		#read the string from the user
		li $v0, 8
		la $a0, input1 #where the string is stored
		addi $a1, $0, 16
		syscall
		
		la $a0, input1 #put the address of the string in a0
		jal strlen #call strlen
		addi $a0, $v0, 0 #move the result to a0
		
		li $v0, 1
		syscall
		
		j loop_main
		
	call_strcmp:
		
		#print the prompt for string 1
		li $v0, 4
		la $a0, msg_prompt1
		syscall
		
		#read string 1 from the user
		li $v0, 8
		la $a0, input1 #where string 1 is stored
		addi $a1, $0, 16
		syscall
		
		#print the prompt for string 2
		li $v0, 4
		la $a0, msg_prompt2
		syscall
		
		#read string 2 from the user
		li $v0, 8
		la $a0, input2 #where string 2 is stored
		addi $a1, $0, 16
		syscall
		
		la $a0, input1 #put the address of string 1 in a0
		la $a1, input2 #put the address of string 2 in a1
		jal strcmp #call strcmp
		addi $a0, $v0, 0 #move the result to a0
		
		li $v0, 1
		syscall
		
		j loop_main
		
	call_strcat:
		
		#print the prompt for string 1
		li $v0, 4
		la $a0, msg_prompt1
		syscall
		
		#read string 1 from the user
		li $v0, 8
		la $a0, input1 #where string 1 is stored
		addi $a1, $0, 16
		syscall
		
		#print the prompt for string 2
		li $v0, 4
		la $a0, msg_prompt2
		syscall
		
		#read string 2 from the user
		li $v0, 8
		la $a0, input2 #where string 2 is stored
		addi $a1, $0, 16
		syscall
		
		la $a0, input1 #put the address of string 1 in a0
		la $a1, input2 #put the address of string 2 in a1
		jal strcat #call strcat
		
		la $a0, 0($v0) #move the result to a0
		li $v0, 4
		syscall	
		
		j loop_main
		
	call_strncat:
		
		#print the prompt for string 1
		li $v0, 4
		la $a0, msg_prompt1
		syscall
		
		#read string 1 from the user
		li $v0, 8
		la $a0, input1 #where string 1 is stored
		addi $a1, $0, 16
		syscall
		
		#print the prompt for string 2
		li $v0, 4
		la $a0, msg_prompt2
		syscall
		
		#read string 2 from the user
		li $v0, 8
		la $a0, input2 #where string 2 is stored
		addi $a1, $0, 16
		syscall
		
		#print the prompt for string 2
		li $v0, 4
		la $a0, msg_prompt_n
		syscall
		
		#read n from the user (into $v0)
		li $v0, 5
		syscall
		addi $a2, $v0, 0
		
		la $a0, input1 #put the address of string 1 in a0
		la $a1, input2 #put the address of string 2 in a1
		jal strncat #call strncat
		
		la $a0, 0($v0) #move the result to a0
		li $v0, 4
		syscall	
		
		j loop_main
		
	call_strncpy:
		
		#print the prompt for string 1
		li $v0, 4
		la $a0, msg_prompt1
		syscall
		
		#read string 1 from the user
		li $v0, 8
		la $a0, input1 #where string 1 is stored
		addi $a1, $0, 16
		syscall
		
		#print the prompt for string 2
		li $v0, 4
		la $a0, msg_prompt2
		syscall
		
		#read string 2 from the user
		li $v0, 8
		la $a0, input2 #where string 2 is stored
		addi $a1, $0, 16
		syscall
		
		#print the prompt for string 2
		li $v0, 4
		la $a0, msg_prompt_n
		syscall
		
		#read n from the user (into $v0)
		li $v0, 5
		syscall
		addi $a2, $v0, 0
		
		la $a0, input1 #put the address of string 1 in a0
		la $a1, input2 #put the address of string 2 in a1
		jal strncpy #call strncpy
		
		la $a0, 0($v0) #move the result to a0
		li $v0, 4
		syscall
		
		j loop_main
		
	exit:
		li $v0, 10
		syscall
