.globl main

.data
	msg_welcome: .asciiz "Welcome to the test program for the functions in string.asm, made by Pedro Figueira"
	input1: .space 64
	input2: .space 32
	msg_menu: .asciiz "\n[0] - Exit\n[1] - strlen\n[2] - strcmp\n[3] - strcat\n[4] - strncat\n[5] - strncpy\n--> "
	msg_prompt1: .asciiz "Enter string 1: "
	msg_prompt2: .asciiz "Enter string 2: "
	msg_prompt_n: .asciiz "Enter n: "
	msg_invalid: .asciiz "Invalid option"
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
	
		#print the option list and read an integer (into $v0)
		la $a0, msg_menu
		jal read_int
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

		#no option matched
		li $v0, 4
		la $a0, msg_invalid
		syscall
		j loop_main
	
	call_strlen:

		#print the prompt for the string and read it
		la $a0, msg_prompt1
		la $a1, input1
		jal read_string
		
		la $a0, input1 #put the address of the string in a0
		jal strlen #call strlen
		addi $a0, $v0, 0 #move the result to a0
		
		li $v0, 1
		syscall
		
		j loop_main
		
	call_strcmp:
		
		#print the prompt for string 1 and read it
		la $a0, msg_prompt1
		la $a1, input1
		jal read_string
		
		#print the prompt for string 2 and read it
		la $a0, msg_prompt2
		la $a1, input2
		jal read_string
		
		la $a0, input1 #put the address of string 1 in a0
		la $a1, input2 #put the address of string 2 in a1
		jal strcmp #call strcmp
		addi $a0, $v0, 0 #move the result to a0
		
		li $v0, 1
		syscall
		
		j loop_main
		
	call_strcat:
		
		#print the prompt for string 1 and read it
		la $a0, msg_prompt1
		la $a1, input1
		jal read_string
		
		#print the prompt for string 2 and read it
		la $a0, msg_prompt2
		la $a1, input2
		jal read_string
		
		la $a0, input1 #put the address of string 1 in a0
		la $a1, input2 #put the address of string 2 in a1
		jal strcat #call strcat
		
		move $a0, $v0 #move the result to a0
		li $v0, 4
		syscall	
		
		j loop_main
		
	call_strncat:
		
		#print the prompt for string 1 and read it
		la $a0, msg_prompt1
		la $a1, input1
		jal read_string
		
		#print the prompt for string 2 and read it
		la $a0, msg_prompt2
		la $a1, input2
		jal read_string
		
		#print the prompt for n and read it (into $v0)
		la $a0, msg_prompt_n
		jal read_int
		addi $a2, $v0, 0
		
		la $a0, input1 #put the address of string 1 in a0
		la $a1, input2 #put the address of string 2 in a1
		jal strncat #call strncat
		
		move $a0, $v0 #move the result to a0
		li $v0, 4
		syscall	
		
		j loop_main
		
	call_strncpy:
		
		#clear input1 so no byte of an earlier run can follow the copy
		li $t0, 64
		loop_clear_input1:
			addi $t0, $t0, -1
			sb $0, input1($t0)
			bgtz $t0, loop_clear_input1
		
		#print the prompt for string 1 and read it
		la $a0, msg_prompt1
		la $a1, input1
		jal read_string
		
		#print the prompt for string 2 and read it
		la $a0, msg_prompt2
		la $a1, input2
		jal read_string
		
		#print the prompt for n and read it (into $v0)
		la $a0, msg_prompt_n
		jal read_int
		addi $a2, $v0, 0
		
		blt $a2, 64, copy_strncpy #cap n at 63 so padding stays in input1 and its last byte stays '\0'
		li $a2, 63
		
		copy_strncpy:
		la $a0, input1 #put the address of string 1 in a0
		la $a1, input2 #put the address of string 2 in a1
		jal strncpy #call strncpy
		
		move $a0, $v0 #move the result to a0
		li $v0, 4
		syscall
		
		j loop_main
		
	exit:
		li $v0, 10
		syscall


read_string: #prints the prompt in $a0, reads up to 31 characters into the buffer in $a1 and strips the newline (uses t0,t1)
	move $t0, $a1
	li $v0, 4
	syscall

	li $v0, 8
	move $a0, $t0
	li $a1, 32
	syscall

	loop_read_string:
		lbu $t1, 0($t0)
		beq $t1, $0, end_read_string #no newline: the line was cut at the limit
		beq $t1, 0x0A, strip_newline
		addi $t0, $t0, 1
		j loop_read_string

	strip_newline:
	sb $0, 0($t0)

	end_read_string:
	jr $ra


read_int: #prints the prompt in $a0 and returns the integer read in $v0
	li $v0, 4
	syscall
	li $v0, 5
	syscall
	jr $ra


#included last so that execution starts at main
.include "string.asm"
