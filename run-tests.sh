#!/bin/sh
# Runs tests.asm and the program-level checks on main.asm with the MARS "mars" command
cd "$(dirname "$0")" || exit 1

step_limit=100000
work=$(mktemp -d) || exit 1
trap 'rm -rf "$work"' EXIT
failed=0

# MARS exits 0 on the step limit and on EOF at a read, so the exit code alone proves nothing
run_mars() {
	mars sm nc ae1 se1 "$step_limit" "$1" >"$work/out" 2>"$work/err"
}

report_failure() {
	echo "not ok - $1"
	sed 's/^/    stdout: /' "$work/out"
	sed 's/^/    stderr: /' "$work/err"
	failed=1
}

run_routine_tests() {
	run_mars tests.asm </dev/null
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
	printf "$2" >"$work/in"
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

run_routine_tests
check_program 'menu strlen "abc" prints 3' '1\nabc\n0\n' 'Enter string 1: 3$'
check_program 'menu strcmp "abc" and "abc" shows 0' '2\nabc\nabc\n0\n' 'Enter string 2: 0$'
check_program 'menu strcat "ab" + "cd" shows abcd' '3\nab\ncd\n0\n' 'Enter string 2: abcd$'
check_program 'menu strncat "ab" + "cd" with n=1 shows abc' '4\nab\ncd\n1\n0\n' 'Enter n: abc$'
check_program 'menu strncpy "abc" into "xxxxx" with n=2 shows abxxx' '5\nxxxxx\nabc\n2\n0\n' 'Enter n: abxxx$'

if [ "$failed" -ne 0 ]; then
	echo "FAIL"
	exit 1
fi
echo "PASS"
