# mips-string-routines

MIPS assembly implementations of the string routines `strlen`, `strcmp`, `strcat`, `strncat` and `strncpy` (in `string.asm`), plus an interactive menu program that calls them (`main.asm`). The code runs in the [MARS](https://github.com/dpetersanderson/MARS) simulator.

## Running

In the dev container (`.devcontainer/`), a `mars` command runs MARS 4.6 in command-line mode only:

```sh
mars sm nc main.asm
```

Outside the container, you need a JDK and `Mars.jar`:

```sh
java -jar Mars.jar sm nc main.asm
```

`sm` starts execution at the `main` label and is required. Without it, the program starts at `strlen`, the first routine in the assembled code, and crashes. `nc` hides MARS's copyright notice.

In the MARS GUI, enable the setting that initializes the program counter to the global `main` label, instead of passing `sm`.

## Menu

The program prints a menu with these options. Each string is read into a 16-byte buffer, so it is limited to 15 characters.

| Option | Routine   | Input                    |
|--------|-----------|--------------------------|
| 0      | Exit      | none                     |
| 1      | `strlen`  | string 1                 |
| 2      | `strcmp`  | strings 1 and 2          |
| 3      | `strcat`  | strings 1 and 2          |
| 4      | `strncat` | strings 1 and 2, then n  |
| 5      | `strncpy` | strings 1 and 2, then n  |

## Tests

In the dev container:

```sh
./run-tests.sh
```

It runs the routine tests in `tests.asm` and a few checks of the menu program. GitHub Actions runs the same script on pull requests and on pushes to `main`.

## Known issues

- [#3](https://github.com/PepeuFBV/mips-string-routines/issues/3): the program needs `sm` (see above). An invalid menu option runs `strlen`. `strlen` assumes a trailing newline and subtracts one, so a 15-character input is reported as 14, and `strcat` and `strncat` overwrite the last character of a 15-character first string.
- [#4](https://github.com/PepeuFBV/mips-string-routines/issues/4): `strcmp` compares lengths only, so two strings of the same length compare as equal.
- [#5](https://github.com/PepeuFBV/mips-string-routines/issues/5): `strcat` copies bytes past the source terminator when the source is empty. `strncat` does not stop at the source terminator, so it copies past it when n is larger than the source, and it does not handle n < 0.
- [#6](https://github.com/PepeuFBV/mips-string-routines/issues/6): `strncpy` does not zero-pad the destination, reads past the source terminator when n is larger than the source, and does not handle n < 0.

## License

MIT. See [LICENSE](LICENSE).
