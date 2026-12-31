.include "string.asm"
.globl main

.data
	str_empty: .asciiz ""
	str_ab: .asciiz "ab"
	str_abc: .asciiz "abc"
	str_abc_newline: .asciiz "abc\n"
	str_a: .asciiz "a"
	str_b: .asciiz "b"
	str_abd: .asciiz "abd"
	str_byte_7f: .byte 0x7f, 0
	str_byte_80: .byte -128, 0 #0x80, MARS warns on the hex form
	#equal strings in separate copies, each followed by a different byte to catch reads past the terminator
	str_abc_x: .byte 'a', 'b', 'c', 0, 'x', 0
	str_abc_y: .byte 'a', 'b', 'c', 0, 'y', 0
	str_empty_x: .byte 0, 'x', 0
	str_empty_y: .byte 0, 'y', 0

	# The destination sits between two canaries, so keep these three lines together
	canary_low: .byte 0x5a, 0x5a, 0x5a, 0x5a
	dest: .asciiz "xxxxx"
	canary_high: .byte 0x5a, 0x5a, 0x5a, 0x5a

	canary_expected: .byte 0x5a, 0x5a, 0x5a, 0x5a
	dest_initial: .asciiz "xxxxx"
	expected_n2: .asciiz "abxxx"
	expected_n0: .asciiz "xxxxx"
	expected_n4: .byte 'a', 'b', 'c', 0, 'x', 0

	#concatenation sources, each followed by non-zero bytes so a read past the terminator shows up
	src_cd: .byte 'c', 'd', 0, 'q', 'r', 0
	src_empty: .byte 0, 'q', 'r', 0
	src_b31: .ascii "FGHIJKLMNOPQRSTUVWXYZ0123456789\0qr\0"
	#initial and expected images: a destination between two "ZZZZ" canaries, 'x' after the terminator
	img_ab: .ascii "ZZZZab\0xxxxxZZZZ"
	img_empty: .ascii "ZZZZ\0xxxxxxxZZZZ"
	img_abcd: .ascii "ZZZZabcd\0xxxZZZZ"
	img_cd: .ascii "ZZZZcd\0xxxxxZZZZ"
	img_a31: .ascii "ZZZZabcdefghijklmnopqrstuvwxyzABCDE\0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxZZZZ"
	img_a31_b31: .ascii "ZZZZabcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789\0xZZZZ"

	name_len_empty: .asciiz "strlen(\"\") returns 0"
	name_len_abc: .asciiz "strlen(\"abc\") returns 3"
	name_len_newline: .asciiz "strlen(\"abc\\n\") returns 4, counting the newline"
	name_cmp_equal: .asciiz "strcmp(\"abc\", \"abc\") returns 0"
	name_cmp_empty: .asciiz "strcmp(\"\", \"\") returns 0"
	name_cmp_shorter: .asciiz "strcmp(\"ab\", \"abc\") returns -1"
	name_cmp_longer: .asciiz "strcmp(\"abc\", \"ab\") returns 1"
	name_cmp_less: .asciiz "strcmp(\"abc\", \"abd\") returns -1"
	name_cmp_greater: .asciiz "strcmp(\"abd\", \"abc\") returns 1"
	name_cmp_first_greater: .asciiz "strcmp(\"b\", \"abc\") returns 1, the first byte outweighs the length"
	name_cmp_first_less: .asciiz "strcmp(\"abc\", \"b\") returns -1, the first byte outweighs the length"
	name_cmp_empty_first: .asciiz "strcmp(\"\", \"a\") returns -1"
	name_cmp_empty_second: .asciiz "strcmp(\"a\", \"\") returns 1"
	name_cmp_high_first: .asciiz "strcmp(\"\\x80\", \"\\x7f\") returns 1, bytes are unsigned"
	name_cmp_high_second: .asciiz "strcmp(\"a\", \"\\x80\") returns -1, bytes are unsigned"
	name_cat_basic_return: .asciiz "strcat \"ab\" + \"cd\" returns the destination address"
	name_cat_basic_mem: .asciiz "strcat \"ab\" + \"cd\" leaves the expected bytes and canaries"
	name_cat_empty_src_return: .asciiz "strcat \"ab\" + \"\" returns the destination address"
	name_cat_empty_src_mem: .asciiz "strcat \"ab\" + \"\" leaves the expected bytes and canaries"
	name_cat_empty_dest_return: .asciiz "strcat \"\" + \"cd\" returns the destination address"
	name_cat_empty_dest_mem: .asciiz "strcat \"\" + \"cd\" leaves the expected bytes and canaries"
	name_cat_both_empty_return: .asciiz "strcat \"\" + \"\" returns the destination address"
	name_cat_both_empty_mem: .asciiz "strcat \"\" + \"\" leaves the expected bytes and canaries"
	name_cat_full_return: .asciiz "strcat of two 31-byte strings into 64 bytes returns the destination address"
	name_cat_full_mem: .asciiz "strcat of two 31-byte strings into 64 bytes leaves the expected bytes and canaries"
	name_n2_return: .asciiz "strncpy n=2 returns the destination address"
	name_n2_dest: .asciiz "strncpy n=2 copies two bytes only"
	name_n2_low: .asciiz "strncpy n=2 keeps the canary before the destination"
	name_n2_high: .asciiz "strncpy n=2 keeps the canary after the destination"
	name_n0_return: .asciiz "strncpy n=0 returns the destination address"
	name_n0_dest: .asciiz "strncpy n=0 leaves the destination unchanged"
	name_n0_low: .asciiz "strncpy n=0 keeps the canary before the destination"
	name_n0_high: .asciiz "strncpy n=0 keeps the canary after the destination"
	name_n4_return: .asciiz "strncpy n=4 returns the destination address"
	name_n4_dest: .asciiz "strncpy n=4 copies the source and its terminator"
	name_n4_low: .asciiz "strncpy n=4 keeps the canary before the destination"
	name_n4_high: .asciiz "strncpy n=4 keeps the canary after the destination"

	#extra images for strncat
	img_abc: .ascii "ZZZZabc\0xxxxZZZZ"
	img_c: .ascii "ZZZZc\0xxxxxxZZZZ"
	name_ncat_short_return: .asciiz "strncat \"ab\" + \"cd\" n=1 returns the destination address"
	name_ncat_short_mem: .asciiz "strncat \"ab\" + \"cd\" n=1 leaves the expected bytes and canaries"
	name_ncat_exact_return: .asciiz "strncat \"ab\" + \"cd\" n=2 returns the destination address"
	name_ncat_exact_mem: .asciiz "strncat \"ab\" + \"cd\" n=2 leaves the expected bytes and canaries"
	name_ncat_long_return: .asciiz "strncat \"ab\" + \"cd\" n=5 returns the destination address"
	name_ncat_long_mem: .asciiz "strncat \"ab\" + \"cd\" n=5 leaves the expected bytes and canaries"
	name_ncat_zero_return: .asciiz "strncat \"ab\" + \"cd\" n=0 returns the destination address"
	name_ncat_zero_mem: .asciiz "strncat \"ab\" + \"cd\" n=0 leaves the expected bytes and canaries"
	name_ncat_empty_src_return: .asciiz "strncat \"ab\" + \"\" n=5 returns the destination address"
	name_ncat_empty_src_mem: .asciiz "strncat \"ab\" + \"\" n=5 leaves the expected bytes and canaries"
	name_ncat_empty_dest_return: .asciiz "strncat \"\" + \"cd\" n=1 returns the destination address"
	name_ncat_empty_dest_mem: .asciiz "strncat \"\" + \"cd\" n=1 leaves the expected bytes and canaries"
	name_ncat_full_return: .asciiz "strncat of two 31-byte strings into 64 bytes n=1000 returns the destination address"
	name_ncat_full_mem: .asciiz "strncat of two 31-byte strings into 64 bytes n=1000 leaves the expected bytes and canaries"
	name_ncat_negative_return: .asciiz "strncat \"ab\" + \"cd\" n=-1 returns the destination address"
	name_ncat_negative_mem: .asciiz "strncat \"ab\" + \"cd\" n=-1 leaves the expected bytes and canaries"

	#strncpy images: n below, equal to and above the source length, never relying on zeroed memory
	img_x: .ascii "ZZZZxxxxxxx\0ZZZZ"
	img_ncpy1: .ascii "ZZZZcxxxxxx\0ZZZZ"
	img_ncpy2: .ascii "ZZZZcdxxxxx\0ZZZZ"
	img_ncpy3: .ascii "ZZZZcd\0xxxx\0ZZZZ"
	img_ncpy6: .ascii "ZZZZcd\0\0\0\0x\0ZZZZ"
	img_ncpy8: .ascii "ZZZZcd\0\0\0\0\0\0ZZZZ"
	img_ncpy_empty4: .ascii "ZZZZ\0\0\0\0xxx\0ZZZZ"
	name_ncpy1_return: .asciiz "strncpy \"cd\" n=1 returns the destination address"
	name_ncpy1_mem: .asciiz "strncpy \"cd\" n=1 copies one byte and adds no terminator"
	name_ncpy2_return: .asciiz "strncpy \"cd\" n=2 returns the destination address"
	name_ncpy2_mem: .asciiz "strncpy \"cd\" n=2 copies two bytes and adds no terminator"
	name_ncpy3_return: .asciiz "strncpy \"cd\" n=3 returns the destination address"
	name_ncpy3_mem: .asciiz "strncpy \"cd\" n=3 copies the terminator"
	name_ncpy6_return: .asciiz "strncpy \"cd\" n=6 returns the destination address"
	name_ncpy6_mem: .asciiz "strncpy \"cd\" n=6 pads with zeros without reading past the source"
	name_ncpy8_return: .asciiz "strncpy \"cd\" n=8 returns the destination address"
	name_ncpy8_mem: .asciiz "strncpy \"cd\" n=8 fills the destination and keeps the canaries"
	name_ncpy_empty_return: .asciiz "strncpy \"\" n=4 returns the destination address"
	name_ncpy_empty_mem: .asciiz "strncpy \"\" n=4 writes four zeros"
	name_ncpy_zero_return: .asciiz "strncpy \"cd\" n=0 returns the destination address"
	name_ncpy_zero_mem: .asciiz "strncpy \"cd\" n=0 writes nothing"
	name_ncpy_negative_return: .asciiz "strncpy \"cd\" n=-1 returns the destination address"
	name_ncpy_negative_mem: .asciiz "strncpy \"cd\" n=-1 writes nothing"

	msg_ok: .asciiz "ok - "
	msg_not_ok: .asciiz "not ok - "
	msg_expected: .asciiz ": expected "
	msg_got: .asciiz ", got "
	msg_offset: .asciiz " at offset "
	msg_pass: .asciiz "PASS\n"
	msg_fail: .asciiz "FAIL\n"
	msg_newline: .asciiz "\n"

	failures: .word 0

	#kept last so that a runaway copy cannot clobber other test data
	cat_area: .space 72

# Calls strlen on a string and asserts its return value
.macro test_strlen (%string, %expected, %name)
	la $a0, %string
	jal strlen
	move $a0, $v0
	li $a1, %expected
	la $a2, %name
	jal assert_eq
.end_macro

# Calls strcmp on two strings and asserts its return value
.macro test_strcmp (%first, %second, %expected, %name)
	la $a0, %first
	la $a1, %second
	jal strcmp
	move $a0, $v0
	li $a1, %expected
	la $a2, %name
	jal assert_eq
.end_macro

# Loads %image into cat_area, concatenates %source onto the destination after the first canary and checks the result
.macro test_concat (%routine, %image, %size, %source, %n, %expected, %name_return, %name_mem)
	la $a0, %image
	li $a1, %size
	jal load_cat_area
	la $a0, cat_area
	addi $a0, $a0, 4
	la $a1, %source
	li $a2, %n
	jal %routine
	move $a0, $v0
	la $a1, cat_area
	addi $a1, $a1, 4
	la $a2, %name_return
	jal assert_eq
	la $a0, cat_area
	la $a1, %expected
	li $a2, %size
	la $a3, %name_mem
	jal assert_mem
.end_macro

# Asserts that both canaries around the destination are untouched
.macro assert_canaries (%name_low, %name_high)
	la $a0, canary_low
	la $a1, canary_expected
	li $a2, 4
	la $a3, %name_low
	jal assert_mem
	la $a0, canary_high
	la $a1, canary_expected
	li $a2, 4
	la $a3, %name_high
	jal assert_mem
.end_macro

# Resets the destination, copies n bytes of "abc" into it and checks return value, bytes and canaries
.macro test_strncpy (%n, %expected, %name_return, %name_dest, %name_low, %name_high)
	jal reset_dest
	la $a0, dest
	la $a1, str_abc
	li $a2, %n
	jal strncpy
	move $a0, $v0
	la $a1, dest
	la $a2, %name_return
	jal assert_eq
	la $a0, dest
	la $a1, %expected
	li $a2, 6
	la $a3, %name_dest
	jal assert_mem
	assert_canaries (%name_low, %name_high)
.end_macro

.text
	main:
	test_strlen (str_empty, 0, name_len_empty)
	test_strlen (str_abc, 3, name_len_abc)
	test_strlen (str_abc_newline, 4, name_len_newline)

	test_strcmp (str_abc_x, str_abc_y, 0, name_cmp_equal)
	test_strcmp (str_empty_x, str_empty_y, 0, name_cmp_empty)
	test_strcmp (str_ab, str_abc, 0xffffffff, name_cmp_shorter) #-1, MARS rejects a minus sign in a macro argument
	test_strcmp (str_abc, str_ab, 1, name_cmp_longer)
	test_strcmp (str_abc, str_abd, 0xffffffff, name_cmp_less)
	test_strcmp (str_abd, str_abc, 1, name_cmp_greater)
	test_strcmp (str_b, str_abc, 1, name_cmp_first_greater)
	test_strcmp (str_abc, str_b, 0xffffffff, name_cmp_first_less)
	test_strcmp (str_empty, str_a, 0xffffffff, name_cmp_empty_first)
	test_strcmp (str_a, str_empty, 1, name_cmp_empty_second)
	test_strcmp (str_byte_80, str_byte_7f, 1, name_cmp_high_first)
	test_strcmp (str_a, str_byte_80, 0xffffffff, name_cmp_high_second)

	#strcat takes no n, so 0 is passed
	test_concat (strcat, img_ab, 16, src_cd, 0, img_abcd, name_cat_basic_return, name_cat_basic_mem)
	test_concat (strcat, img_ab, 16, src_empty, 0, img_ab, name_cat_empty_src_return, name_cat_empty_src_mem)
	test_concat (strcat, img_empty, 16, src_cd, 0, img_cd, name_cat_empty_dest_return, name_cat_empty_dest_mem)
	test_concat (strcat, img_empty, 16, src_empty, 0, img_empty, name_cat_both_empty_return, name_cat_both_empty_mem)
	test_concat (strcat, img_a31, 72, src_b31, 0, img_a31_b31, name_cat_full_return, name_cat_full_mem)

	test_strncpy (2, expected_n2, name_n2_return, name_n2_dest, name_n2_low, name_n2_high)
	test_strncpy (0, expected_n0, name_n0_return, name_n0_dest, name_n0_low, name_n0_high)
	test_strncpy (4, expected_n4, name_n4_return, name_n4_dest, name_n4_low, name_n4_high)

	test_concat (strncat, img_ab, 16, src_cd, 1, img_abc, name_ncat_short_return, name_ncat_short_mem)
	test_concat (strncat, img_ab, 16, src_cd, 2, img_abcd, name_ncat_exact_return, name_ncat_exact_mem)
	test_concat (strncat, img_ab, 16, src_cd, 5, img_abcd, name_ncat_long_return, name_ncat_long_mem)
	test_concat (strncat, img_ab, 16, src_cd, 0, img_ab, name_ncat_zero_return, name_ncat_zero_mem)
	test_concat (strncat, img_ab, 16, src_empty, 5, img_ab, name_ncat_empty_src_return, name_ncat_empty_src_mem)
	test_concat (strncat, img_empty, 16, src_cd, 1, img_c, name_ncat_empty_dest_return, name_ncat_empty_dest_mem)
	test_concat (strncat, img_a31, 72, src_b31, 1000, img_a31_b31, name_ncat_full_return, name_ncat_full_mem)
	test_concat (strncat, img_ab, 16, src_cd, 0xffffffff, img_ab, name_ncat_negative_return, name_ncat_negative_mem) #n=-1

	test_concat (strncpy, img_x, 16, src_cd, 1, img_ncpy1, name_ncpy1_return, name_ncpy1_mem)
	test_concat (strncpy, img_x, 16, src_cd, 2, img_ncpy2, name_ncpy2_return, name_ncpy2_mem)
	test_concat (strncpy, img_x, 16, src_cd, 3, img_ncpy3, name_ncpy3_return, name_ncpy3_mem)
	test_concat (strncpy, img_x, 16, src_cd, 6, img_ncpy6, name_ncpy6_return, name_ncpy6_mem)
	test_concat (strncpy, img_x, 16, src_cd, 8, img_ncpy8, name_ncpy8_return, name_ncpy8_mem)
	test_concat (strncpy, img_x, 16, src_empty, 4, img_ncpy_empty4, name_ncpy_empty_return, name_ncpy_empty_mem)
	test_concat (strncpy, img_x, 16, src_cd, 0, img_x, name_ncpy_zero_return, name_ncpy_zero_mem)
	test_concat (strncpy, img_x, 16, src_cd, 0xffffffff, img_x, name_ncpy_negative_return, name_ncpy_negative_mem) #n=-1, keep last

	lw $t0, failures
	bne $t0, $0, exit_fail

	li $v0, 4
	la $a0, msg_pass
	syscall
	li $v0, 10
	syscall

	exit_fail:
	li $v0, 4
	la $a0, msg_fail
	syscall
	li $v0, 17 #exit with a status code
	li $a0, 1
	syscall


reset_dest: #copies the initial content back into dest (uses t0,t1,t2,t3)
	la $t0, dest_initial
	la $t1, dest
	li $t2, 6
	loop_reset_dest:
		lb $t3, 0($t0)
		sb $t3, 0($t1)
		addi $t0, $t0, 1
		addi $t1, $t1, 1
		addi $t2, $t2, -1
		bgtz $t2, loop_reset_dest
	jr $ra


load_cat_area: #copies a1 bytes from a0 into cat_area (uses t0,t2)
	la $t0, cat_area
	loop_load_cat_area:
		lb $t2, 0($a0)
		sb $t2, 0($t0)
		addi $a0, $a0, 1
		addi $t0, $t0, 1
		addi $a1, $a1, -1
		bgtz $a1, loop_load_cat_area
	jr $ra


assert_eq: #a0 = actual, a1 = expected, a2 = test name (uses t0,t1)
	move $t0, $a0
	move $t1, $a1
	bne $t0, $t1, fail_eq

	li $v0, 4
	la $a0, msg_ok
	syscall
	move $a0, $a2
	syscall
	la $a0, msg_newline
	syscall
	jr $ra

	fail_eq:
	li $v0, 4
	la $a0, msg_not_ok
	syscall
	move $a0, $a2
	syscall
	la $a0, msg_expected
	syscall
	li $v0, 1
	move $a0, $t1
	syscall
	li $v0, 4
	la $a0, msg_got
	syscall
	li $v0, 1
	move $a0, $t0
	syscall
	li $v0, 4
	la $a0, msg_newline
	syscall
	j count_failure


assert_mem: #a0 = actual address, a1 = expected address, a2 = length, a3 = test name (uses t0,t1,t2,t3,t4)
	move $t0, $a0
	move $t1, $a1
	li $t2, 0 #offset
	loop_assert_mem:
		beq $t2, $a2, pass_mem
		lbu $t3, 0($t0)
		lbu $t4, 0($t1)
		bne $t3, $t4, fail_mem
		addi $t0, $t0, 1
		addi $t1, $t1, 1
		addi $t2, $t2, 1
		j loop_assert_mem

	pass_mem:
	li $v0, 4
	la $a0, msg_ok
	syscall
	move $a0, $a3
	syscall
	la $a0, msg_newline
	syscall
	jr $ra

	fail_mem: #reports the first differing byte as a number
	li $v0, 4
	la $a0, msg_not_ok
	syscall
	move $a0, $a3
	syscall
	la $a0, msg_expected
	syscall
	li $v0, 1
	move $a0, $t4
	syscall
	li $v0, 4
	la $a0, msg_got
	syscall
	li $v0, 1
	move $a0, $t3
	syscall
	li $v0, 4
	la $a0, msg_offset
	syscall
	li $v0, 1
	move $a0, $t2
	syscall
	li $v0, 4
	la $a0, msg_newline
	syscall
	j count_failure


count_failure: #adds one to the failure count and returns to the assertion's caller
	lw $t0, failures
	addi $t0, $t0, 1
	sw $t0, failures
	jr $ra
