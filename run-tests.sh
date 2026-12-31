#!/bin/sh
# Runs tests.asm and the program-level checks on main.asm with the MARS "mars" command
cd "$(dirname "$0")" || exit 1

step_limit=100000
work=$(mktemp -d) || exit 1
trap 'rm -rf "$work"' EXIT
failed=0

# MARS exits 0 on the step limit and on EOF at a read, so the exit code alone proves nothing
run_mars() {
	mars nc ae1 se1 "$step_limit" "$@" >"$work/out" 2>"$work/err"
}

report_failure() {
	echo "not ok - $1"
	sed 's/^/    stdout: /' "$work/out"
	sed 's/^/    stderr: /' "$work/err"
	failed=1
}

run_routine_tests() {
	run_mars sm tests.asm </dev/null
	status=$?
	last_line=$(grep -v '^$' "$work/out" | tail -n 1)
	if [ "$status" -eq 0 ] && [ "$last_line" = "PASS" ]; then
		grep '^ok - ' "$work/out"
	else
		report_failure "tests.asm (exit $status)"
	fi
}

# Arguments: test name, program input in printf format, pattern for the result next to its prompt
check_program() {
	printf -- "$2" >"$work/in"
	run_mars main.asm <"$work/in"
	status=$?
	if [ "$status" -eq 0 ] &&
		grep -q "$3" "$work/out" &&
		! grep -q 'maximum step limit' "$work/out" &&
		! grep -q 'Exception' "$work/err"; then
		echo "ok - $1"
	else
		report_failure "$1 (exit $status)"
	fi
}

a15=abcdefghijklmno
a31=abcdefghijklmnopqrstuvwxyzABCDE
b31=FGHIJKLMNOPQRSTUVWXYZ0123456789

run_routine_tests
check_program 'menu rejects option 6' '6\n0\n' '^--> Invalid option$'
check_program 'menu rejects option -1' '-1\n0\n' '^--> Invalid option$'
check_program 'menu keeps working after an invalid option' '9\n1\nabc\n0\n' 'Enter string 1: 3$'
check_program 'menu strlen of 15 characters prints 15' "1\n$a15\n0\n" 'Enter string 1: 15$'
check_program 'menu strlen of 31 characters prints 31' "1\n$a31\n0\n" 'Enter string 1: 31$'
check_program 'menu strlen truncates input to 31 characters' "1\n${a31}FGH\n0\n" 'Enter string 1: 31$'
check_program 'menu strcat keeps the last of 15 characters' "3\n$a15\nXY\n0\n" "Enter string 2: ${a15}XY\$"
check_program 'menu strcat joins two 31-character strings' "3\n$a31\n$b31\n0\n" "Enter string 2: $a31$b31\$"
check_program 'menu strncat joins two 31-character strings with n=1000' "4\n$a31\n$b31\n1000\n0\n" "Enter n: $a31$b31\$"
check_program 'menu strlen "abc" prints 3' '1\nabc\n0\n' 'Enter string 1: 3$'
check_program 'menu strcmp "abc" and "abc" shows 0' '2\nabc\nabc\n0\n' 'Enter string 2: 0$'
check_program 'menu strcmp "abc" and "abd" shows -1' '2\nabc\nabd\n0\n' 'Enter string 2: -1$'
check_program 'menu strcat "ab" + "cd" shows abcd' '3\nab\ncd\n0\n' 'Enter string 2: abcd$'
check_program 'menu strncat "ab" + "cd" with n=1 shows abc' '4\nab\ncd\n1\n0\n' 'Enter n: abc$'
check_program 'menu strncat "ab" + "cd" with n=-1 shows ab' '4\nab\ncd\n-1\n0\n' 'Enter n: ab$'
check_program 'menu strncpy "abc" into "xxxxx" with n=2 shows abxxx' '5\nxxxxx\nabc\n2\n0\n' 'Enter n: abxxx$'
check_program 'menu strncpy with n=-1 leaves string 1 unchanged' '5\nxxxxx\nabc\n-1\n0\n' 'Enter n: xxxxx$'
check_program 'menu strncpy with the smallest integer as n leaves string 1 unchanged' '5\nxxxxx\nabc\n-2147483648\n0\n' 'Enter n: xxxxx$'
check_program 'menu strncpy with n=1000 prints string 2' '5\nx\nabc\n1000\n0\n' 'Enter n: abc$'
check_program 'menu strncpy with n=1000 keeps the program data intact' '5\nx\nabc\n1000\n1\nabc\n0\n' 'Enter string 1: 3$'
check_program 'menu strncpy shows no bytes of an earlier run' "3\n$a31\n$b31\n5\nx\nabcdef\n4\n0\n" 'Enter n: abcd$'

if [ "$failed" -ne 0 ]; then
	echo "FAIL"
	exit 1
fi
echo "PASS"
