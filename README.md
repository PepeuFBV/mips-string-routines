# mips-string-routines

MIPS assembly implementations of the string routines `strlen`, `strcmp`, `strcat`, `strncat` and `strncpy` (in `string.asm`), plus an interactive menu program that calls them (`main.asm`). The code runs in the [MARS](https://github.com/dpetersanderson/MARS) simulator.

## Running

In the dev container (`.devcontainer/`), a `mars` command runs MARS 4.6 in command-line mode only:

```sh
mars nc main.asm
```

Outside the container, you need a JDK and `Mars.jar`:

```sh
java -jar Mars.jar nc main.asm
```

`nc` hides MARS's copyright notice.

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

## Tests

In the dev container:

```sh
./run-tests.sh
```

It runs the routine tests in `tests.asm` and a few checks of the menu program. GitHub Actions runs the same script on pull requests and on pushes to `main`.

## Known issues

- [#4](https://github.com/PepeuFBV/mips-string-routines/issues/4): `strcmp` compares lengths only, so two strings of the same length compare as equal.
- [#5](https://github.com/PepeuFBV/mips-string-routines/issues/5): `strcat` copies bytes past the source terminator when the source is empty. `strncat` does not stop at the source terminator, so it copies past it when n is larger than the source, and it does not handle n < 0.
- [#6](https://github.com/PepeuFBV/mips-string-routines/issues/6): `strncpy` does not zero-pad the destination, reads past the source terminator when n is larger than the source, and does not handle n < 0.

## License

MIT. See [LICENSE](LICENSE).
