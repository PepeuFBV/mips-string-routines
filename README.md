# mips-string-routines

MIPS assembly implementations of the string routines `strlen`, `strcmp`, `strcat`, `strncat` and `strncpy` (in `string.asm`), plus an interactive menu program that calls them (`main.asm`). The code runs in the [MARS](https://github.com/dpetersanderson/MARS) simulator.

## Repository structure

| Path                          | Contents                                                                 |
|-------------------------------|--------------------------------------------------------------------------|
| `string.asm`                  | The five routines. It has no `main`, so other programs include it.       |
| `main.asm`                    | The menu program. It includes `string.asm`.                              |
| `tests.asm`                   | Tests for the routines. It includes `string.asm`.                        |
| `run-tests.sh`                | Runs `tests.asm` and the menu checks.                                    |
| `.devcontainer/`              | Dev container. `Dockerfile` installs MARS 4.6 and the `mars` command.    |
| `.github/workflows/tests.yml` | CI workflow that runs `run-tests.sh` in the dev container image.         |
| `LICENSE`, `README.md`        | License and this document.                                               |

## Running

In the dev container (`.devcontainer/`), a `mars` command runs MARS 4.6 in command-line mode only:

```sh
mars nc main.asm
```

Outside the container, you need a JDK and `Mars.jar`:

```sh
java -jar Mars.jar nc main.asm
```

`nc` hides MARS's copyright notice. The dev container uses a JDK 21 image and the MARS 4.6 jar, both set in `.devcontainer/Dockerfile`.

To build the dev container image without VS Code, use the command CI uses, then run the menu in it:

```sh
docker build -t mips-string-routines .devcontainer
docker run --rm -i -u vscode -v "$PWD":/w -w /w mips-string-routines mars nc main.asm
```

## Menu

The program prints a menu with these options. Each string is limited to 31 characters, and the rest of a longer line is discarded. The newline is not part of the string. Any other integer option prints `Invalid option` and shows the menu again. Input that is not an integer, for the option or for n, stops the program with a runtime error.

| Option | Routine   | Input                    |
|--------|-----------|--------------------------|
| 0      | Exit      | none                     |
| 1      | `strlen`  | string 1                 |
| 2      | `strcmp`  | strings 1 and 2          |
| 3      | `strcat`  | strings 1 and 2          |
| 4      | `strncat` | strings 1 and 2, then n  |
| 5      | `strncpy` | strings 1 and 2, then n  |

For `strncpy`, n of 0 or less leaves string 1 unchanged. If n is at most the length of string 2, no terminator is copied, so the rest of string 1 is printed after the copied characters. If n is larger, the result is string 2. The menu treats n above 63 as 63, which keeps the copy inside the 64-byte buffer for string 1.

## Tests

In the dev container:

```sh
./run-tests.sh
```

It runs the routine tests in `tests.asm` and a set of checks of the menu program. Each passing check prints `ok - ` followed by its name. A failing check prints `not ok - ` and its details, the last line is `FAIL`, and the script exits with status 1. Otherwise the last line is `PASS`.

The script calls `mars`, so the command must be on `PATH` when you run it outside the container. MARS can exit with status 0 after a runtime error or at the step limit, so the menu checks also fail on an `Exception` message or on the step limit (100000 steps).

### Continuous integration

`.github/workflows/tests.yml` runs on pull requests and on pushes to `main`. It builds the image from `.devcontainer/` and runs `./run-tests.sh` in it, with no network access and the repository mounted read-only.

## Calling the routines from another program

The routines take their arguments in `$a0` to `$a2`, return their result in `$v0`, and are called with `jal`. This program prints the length of a string:

```mips
.data
text: .asciiz "hello"
.text
main:
	la $a0, text
	jal strlen        # $v0 = 5
	move $a0, $v0
	li $v0, 1         # print the integer
	syscall
	li $v0, 10        # exit
	syscall
.include "string.asm"
```

The path in `.include` is relative to the file that contains it. If the `.include` line comes before your code, MARS starts at the first instruction of `string.asm`. In that case, mark your `main` label with `.globl main` and run the file with `sm`, as `run-tests.sh` does for `tests.asm`: `mars nc sm yourfile.asm`. Labels in `string.asm`, such as `loop_strlen`, share the program's symbol table, so your program must not define them.

## Function contracts

The table lists every register each routine writes, and the stack it uses. Registers not listed keep their values: `$a3`, `$s2` to `$s7`, `$t3` to `$t9` and `$at`. `$ra` and `$sp` have their values back when a routine returns.

| Routine   | Arguments                    | Returns in `$v0`                 | Overwrites                                                     | Saves and restores | Stack                 |
|-----------|------------------------------|----------------------------------|----------------------------------------------------------------|--------------------|-----------------------|
| `strlen`  | `$a0` string                 | Length, not counting the `\0`    | `$t0` to `$t2`, `$v0`                                          | nothing            | none                  |
| `strcmp`  | `$a0`, `$a1` strings 1 and 2 | -1, 0 or 1                       | `$t0`, `$t1`, `$v0`, `$a0` and `$a1` (both advance)            | nothing            | none                  |
| `strcat`  | `$a0` dest, `$a1` source     | `$a0` (the dest address)         | `$t0` to `$t2`, `$v0`, `$a1` (advances); calls `strlen`        | `$s0`, `$ra`       | 8 bytes, restored     |
| `strncat` | `$a0` dest, `$a1` source, `$a2` n | `$a0` (the dest address)    | `$t0` to `$t2`, `$v0`, `$a1` (advances); calls `strlen`        | `$s0`, `$s1`, `$ra` | 12 bytes, restored   |
| `strncpy` | `$a0` dest, `$a1` source, `$a2` n | `$a0` (the dest address)    | `$t0`, `$t1`, `$v0`, `$a0` and `$a1` (advance when n > 0)      | nothing            | none                  |

Edge cases and overlapping buffers:

| Routine   | Empty strings                                              | n <= 0                          | Overlapping buffers                                                                                                                                                                 |
|-----------|------------------------------------------------------------|---------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `strlen`  | `""` gives 0                                               | -                               | Only reads, so overlap is harmless                                                                                                                                                  |
| `strcmp`  | `""` and `""` give 0; `""` and `"a"` give -1               | -                               | Only reads, so overlap is harmless                                                                                                                                                  |
| `strcat`  | `""` as source leaves dest unchanged; `""` as dest copies source | -                         | Not supported. The copy reads bytes it has just written and does not stop at the old `\0`: `strcat(d, d+1)` on `"ab"` was still running at 3000 steps                              |
| `strncat` | `""` as source appends nothing                             | Appends nothing; dest unchanged | Not supported, as for `strcat`, but at most n bytes are copied                                                                                                                      |
| `strncpy` | `""` with n writes n zero bytes                            | Writes nothing; returns dest    | A destination before the source is fine: `strncpy(p, p+1, 3)` on `"abcd"` gives `"bcdd"`. A destination after the source reads its own output: `strncpy(p+1, p, 3)` on `"abc"` gives `"aaaa"` |

## Memory and limitations

- The routines do no bounds checks and allocate nothing, so the caller provides the memory. The destination must hold these bytes, counting the `\0` where one is written:
  - `strcat`: `strlen(dest) + strlen(src) + 1`.
  - `strncat`: `strlen(dest) + min(n, strlen(src)) + 1`.
  - `strncpy`: n bytes. It writes no `\0` when `strlen(src)` is n or more.
- A string is a sequence of bytes that ends at the first `\0`. Bytes are compared as unsigned values.
- `strcat` and `strncat` use stack space below `$sp`, so `$sp` must point to writable memory. The other routines use no stack.
- Addresses are not checked for NULL or for invalid memory. Calling `strlen` with 0 as the string stops MARS with `address out of range 0x00000000`.
- Differences from standard C:
  - `strcmp` returns exactly -1, 0 or 1. C only guarantees the sign.
  - `n` is a signed 32-bit value, so `strncat` and `strncpy` treat n of 0 or less as "copy nothing". C takes `size_t`, where a negative n is a very large count.
  - The routines change their argument registers, as the table shows. C functions do not expose this.
- The menu limits its strings to 31 characters, and its buffers are 64 bytes for string 1 and 32 bytes for string 2 (see Menu). Its `strcat` and `strncat` results therefore fit in the 64-byte buffer.

## License

MIT. See [LICENSE](LICENSE).
