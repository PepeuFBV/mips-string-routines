#author: Pedro Figueira Bôa-Viagem
.text


strlen: #takes a string and counts its characters (uses t0,t1,t2)
	
	addi $t2, $0, 0 #counter
	loop_strlen:                 
		add $t0, $t2, $a0 #add the counter to the string address to get the current character
		lb $t1, 0($t0) #t1 = current character
		beq $t1, $0, end_strlen #jump to the end if the character is '\0'
		addi $t2, $t2, 1 #add 1 to the counter (t2)
		j loop_strlen #restart the loop
	end_strlen:
	addi $v0, $t2, 0 #move the counter to $v0
	jr $ra #return to the caller
		
		
strcmp: #compares two strings byte by byte as unsigned values: -1 if the first sorts before the second, 1 if after, 0 if equal (uses t0,t1)

	loop_strcmp:
		lbu $t0, 0($a0) #current byte of string 1
		lbu $t1, 0($a1) #current byte of string 2
		bne $t0, $t1, differ_strcmp #the first differing byte decides, including the '\0' of a shorter string
		beq $t0, $0, equal_strcmp #both strings ended together
		addi $a0, $a0, 1 #next byte of string 1
		addi $a1, $a1, 1 #next byte of string 2
		j loop_strcmp
		
	equal_strcmp:
	addi $v0, $0, 0 #return 0
	jr $ra #return to the caller

	differ_strcmp:
	sltu $t0, $t0, $t1 #t0 = 1 if the byte of string 1 is smaller
	addi $v0, $0, 1 #return 1 if string 1 sorts after string 2
	beq $t0, $0, end_strcmp
	addi $v0, $0, -1 #return -1 if string 1 sorts before string 2

	end_strcmp:
	jr $ra #return to the caller
		
		
strcat: #takes 2 strings and appends the second to the end of the first
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	
	jal strlen #get the length of the first string (a0)
	addi $s0, $v0, 0 #save the length of the first string in s0
	
	add $s0, $s0, $a0 #go to the end of the first string
	
	lb $s1, 0($a1) #load the first character of the second string
	sb $s1, 0($s0) #store it at the end position of the first string
	
	loop_strcat: 
		addi $s0, $s0, 1 #next byte of string 1
		addi $a1, $a1, 1 #next byte of string 2
		
		lb $s1, 0($a1) #next character of string 2
		beq $s1, $0, end_strcat #if the character is '\0', go to the end
		sb $s1, 0($s0) #store the character at the current position of string 1
		j loop_strcat
		
	end_strcat:
	sb $0, 0($s0) #store '\0' at the end of string 1
	addi $v0, $a0, 0 #return the modified string 1
			
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra #return to the caller
	
	
strncat: #takes 2 strings and appends n characters of the second to the end of the first
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	
	jal strlen #get the length of string 1
	addi $s0, $v0, 0 #load the length of string 1 into s0
	
	add $s0, $s0, $a0 #s0 = end position of string 1
	
	beq $a2, $0, end_strncat #if n == 0, go to the end
	lb $s1, 0($a1) #load the first character of string 2
	sb $s1, 0($s0) #store it at the end position of string 1
	
	addi $a2, $a2, -1 #subtract 1 from n because the counter starts at 0
	addi $t0, $0, 0 #counter
	loop_strncat:
		addi $s0, $s0, 1 #next byte
		addi $a1, $a1, 1 #next byte
		
		lb $s1, 0($a1) #next character of string 2
		beq $t0, $a2, end_strncat #check whether counter == n (length to copy)
		sb $s1, 0($s0) #store the character at s0
		addi $t0, $t0, 1 #counter + 1
		j loop_strncat
		
	end_strncat:
		
	sb $0, 0($s0) #store '\0' at the end of the string
	addi $v0, $a0, 0 #return the modified string 1
			
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra
	
	
strncpy: #takes 2 strings and copies n characters of string 2 to the start of string 1
	
	addi $t0, $0, 0 #counter = t0
	loop_strncpy: #stops only when counter == n
		beq $t0, $a2, end_strncpy #if counter == n, go to the end
		
		lb $t1, 0($a1) #load a character of string 2
		sb $t1, 0($a0) #store the character in string 1
	
		addi $a1,$a1, 1 #next byte
		addi $a0, $a0, 1 #next byte
		addi $t0, $t0, 1 #counter++
		j loop_strncpy
	
	end_strncpy:
	mul $t0, $t0, -1 #negate the counter to get back to the start of string 1
	add $a0, $a0, $t0 #go back to the start of the string using -counter

	addi $v0, $a0, 0 #load the new string 1 into v0

	jr $ra
