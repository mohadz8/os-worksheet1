# Worksheet 1: An echo of Assembler

**Module:** UFCFWK-15-2 Operating Systems
**Author:** Mohamed Seif El Islam Arar

This repo contains my solutions to Worksheet 1. All programs are written in 32-bit x86 assembly (NASM) and are called from a small C driver (`src/driver.c`). Input and output use the `asm_io` library from *PC Assembly Language* (`src/asm_io.asm`, `src/asm_io.inc`). Everything is built with the `Makefile` in the repo root.

## Repo layout

```
README.md
Makefile
.gitignore
images/                 screenshots used in this README
src/
  asm_io.inc, asm_io.asm   I/O library (provided)
  driver.c                 C main() that calls asm_main
  task1.asm                Task 1: add two globals
  task1_2.asm              Task 1: read two numbers and print their sum
  task2_welcome.asm        Task 2: name + count welcome loop
  task2_array_sum.asm      Task 2: sum an array of 1..100
  task2_range_sum.asm      Task 2: sum a user-chosen range
```

> **Note on sources:** `task1.asm` and `task1_2.asm` are the "Our First Program" examples from the week 8 lecture (slides 18 and 22). Slide 18 ends at `mov eax, 0` without a `ret`, so I added `ret` (otherwise the CPU runs past the end of `asm_main` and crashes) and a `call print_nl`. The worksheet's Task 2 also says "translate the following C programs", but no C programs appear in the PDF, so for each Task 2 program I show the C code it is a translation of.

## Building

```
make          # builds every program (default target "all")
make task1    # builds just one program
make clean    # removes all .o files and executables
```

The linker prints warnings about `.note.GNU-stack` and `DT_TEXTREL in a PIE`. These are warnings, not errors: modern gcc builds position-independent executables by default, and hand-written assembly that uses absolute addresses like `[integer1]` isn't position-independent. The programs still build and run correctly.

---

## Task 1: Adding two integers from global memory

### What it does
`task1` adds two integers stored in global memory (15 and 6), stores the result in a third global variable and prints it with `print_int`.

### Key code

```nasm
segment .data
integer1    dd  15
integer2    dd  6

segment .bss
result      resd 1
...
        mov     eax, [integer1] ; load the value at integer1
        add     eax, [integer2] ; eax = 15 + 6
        mov     [result], eax   ; store the sum
        call    print_int       ; print eax
```

### How it works
`driver.c` contains `main()`, which calls `asm_main`. `asm_main` is marked `global` so the linker can connect the call. The function saves the registers with `pusha`, because the cdecl calling convention says C expects them unchanged. It then loads `integer1` into `eax`, adds `integer2`, stores the result in the `.bss` variable `result` and calls `print_int`, which prints whatever is in `eax`. Finally it restores the registers, puts the return value 0 in `eax` (cdecl returns values in `eax`) and returns to `main`.

The square brackets matter: `[integer1]` is the value stored at that address, while `integer1` on its own would be the address.

### Build and run

```
make task1
./task1
```

![Task 1 running](images/task1.png)
*Screenshot: building `task1` with the worksheet's nasm/gcc commands and running it, which prints `21`.*

### Testing

| Test case | Expected result | Actual result |
|---|---|---|
| Run `./task1` | Prints `21` | Prints `21` |
| Build twice with `make task1` | Second run says it is up to date | Up to date |

---

## Task 1 (second program): task1_2

### What it does
The slide 22 program: it asks for two integers, adds them and prints `The sum of X and Y is: Z`.

### Key code

```nasm
        mov     eax, msg1               ; note that this is a pointer!
        call    print_string
        call    read_int                ; read the first integer
        mov     [integer1], eax         ; store it in memory
        ...
        mov     eax, [integer1]         ; eax = first integer
        add     eax, [integer2]         ; eax += second integer
        mov     [result], eax           ; store the result
        mov     eax, msg2               ; note that this is a pointer
        call    print_string
        mov     eax, [integer1]         ; note that this is a value
        call    print_int
```

### How it works
Both prompts reuse `msg1`. `read_int` returns each number in `eax`, so it is stored in a `.bss` variable straight away, before the next call overwrites `eax`. The sum is stored in `result`. The output line is built from seven calls that alternate between strings and numbers. The key difference is the brackets: `mov eax, msg2` puts the *address* of the string in `eax` (what `print_string` needs), while `mov eax, [integer1]` loads the *value* stored there (what `print_int` needs).

### Build and run

```
make task1_2
./task1_2
```

![task1_2 running](images/task1_2.png)
*Screenshot: entering 5 and 7 gives `The sum of 5 and 7 is: 12`, and 2147483647 + 1 overflows to `-2147483648`.*

### Testing

| Test case | Input | Expected result | Actual result |
|---|---|---|---|
| Two positives | 5, 7 | `The sum of 5 and 7 is: 12` | As expected |
| Two negatives | -4, -6 | sum -10 | -10 |
| Zeros | 0, 0 | sum 0 | 0 |
| Overflow (edge) | 2147483647, 1 | -2147483648 (32-bit signed wrap-around) | -2147483648 |

---

## Task 2: Loops and conditionals

### 2a. Welcome message (`task2_welcome`)

#### What it does
Asks for the user's name and how many times to welcome them. If the number is greater than 50 and less than 100, it prints a numbered welcome message that many times. Otherwise it prints an error.

#### C equivalent (what I translated)

```c
if (count <= 50 || count >= 100) {
    printf("Error ...");
} else {
    for (int i = 1; i <= count; i++)
        printf("%d: Welcome, %s!\n", i, name);
}
```

#### Key code

```nasm
; check 50 < count < 100
        cmp     eax, 50
        jle     out_of_range            ; count <= 50
        cmp     eax, 100
        jge     out_of_range            ; count >= 100

        mov     ecx, 1                  ; i = 1
welcome_loop:
        cmp     ecx, [count]            ; i > count ?
        jg      done
        ...                             ; print "i: Welcome, <name>!"
        inc     ecx
        jmp     welcome_loop
```

#### How it works
`asm_io` has no function to read a whole string, so the name is read one character at a time with `read_char` and stored in a 64-byte buffer until the user presses Enter. The loop stops storing after 63 characters, so there is always room for the terminating 0 byte and a long name can't overflow the buffer. The count is read with `read_int`.

The `if` statement becomes two compare-and-jump pairs. I used `jle` and `jge`, which are signed comparisons, so a negative number is correctly treated as too small. The `for` loop uses `ecx` as the counter: compare at the top, jump out when finished, otherwise print and jump back. `ecx` stays correct across the `print_*` calls because the `asm_io` functions save and restore all registers.

#### Build and run

```
make task2_welcome
./task2_welcome
```

![Welcome program, valid input](images/task2_welcome_ok.png)
*Screenshot: entering a name and 52, showing the first and last welcome lines.*

![Welcome program, invalid input](images/task2_welcome_error.png)
*Screenshot: entering 50 and 100, both showing the error message.*

#### Testing

| Test case | Input | Expected result | Actual result |
|---|---|---|---|
| Normal | Moha, 60 | 60 numbered welcome lines | 60 lines |
| Lower edge (just valid) | Moha, 51 | 51 lines | 51 lines |
| Upper edge (just valid) | Moha, 99 | 99 lines | 99 lines |
| Lower boundary (invalid) | Moha, 50 | Error message | Error message |
| Upper boundary (invalid) | Moha, 100 | Error message | Error message |
| Negative number | Moha, -5 | Error message | Error message |
| Empty name | (Enter), 55 | 55 lines of `Welcome, !` | As expected |
| Very long name (100 chars) | 100 × `A`, 52 | Name cut to 63 chars, no crash | As expected |

### 2b. Summing an array (`task2_array_sum`)

#### What it does
Defines a 100-element array, fills it with the numbers 1 to 100 and prints their sum.

#### C equivalent (what I translated)

```c
int array[100];
int sum = 0;
for (int i = 0; i < 100; i++) array[i] = i + 1;
for (int i = 0; i < 100; i++) sum += array[i];
```

#### Key code

```nasm
init_loop:
        cmp     ecx, ARRAY_SIZE         ; i < 100 ?
        jge     init_done
        mov     eax, ecx
        inc     eax                     ; eax = i + 1
        mov     [array + ecx*4], eax    ; array[i] = i + 1
        inc     ecx
        jmp     init_loop
```

#### How it works
The array is reserved in `.bss` with `resd 100` (100 four-byte integers). Element `i` lives at `array + i*4`, and x86 lets me write that address directly as `[array + ecx*4]`. The first loop fills the array, and the second loop adds every element into `eax`. Before printing the message I move the sum into `ebx`, because `print_string` needs the message address in `eax`.

#### Build and run

```
make task2_array_sum
./task2_array_sum
```

![Array sum](images/task2_array_sum.png)
*Screenshot: output `Sum of the array 1..100 = 5050`.*

#### Testing

| Test case | Expected result | Actual result |
|---|---|---|
| Run program | 5050 (= 100 × 101 / 2) | 5050 |

### 2c. Summing a range (`task2_range_sum`)

#### What it does
Uses the same array, asks the user for a start and end position (1 to 100), checks the range is valid and prints the sum of just that part of the array.

#### C equivalent (what I translated)

```c
if (start < 1 || start > end || end > 100) {
    printf("Error: invalid range ...");
} else {
    int sum = 0;
    for (int i = start - 1; i < end; i++) sum += array[i];
}
```

#### Key code

```nasm
        mov     eax, [range_start]
        cmp     eax, 1
        jl      invalid                 ; start < 1
        cmp     eax, [range_end]
        jg      invalid                 ; start > end
        mov     eax, [range_end]
        cmp     eax, ARRAY_SIZE
        jg      invalid                 ; end > 100
```

#### How it works
Positions are 1-based for the user, but array indexes are 0-based, so the loop starts at `start - 1` (`dec ecx`) and stops when the index reaches `end`, so the last index used is `end - 1`. Three checks make sure `1 <= start <= end <= 100`. Any failed check jumps to `invalid`, which prints an error instead of reading outside the array.

#### Build and run

```
make task2_range_sum
./task2_range_sum
```

![Range sum](images/task2_range_sum.png)
*Screenshot: a valid range (10 to 20 = 165) and an invalid range (20 to 10) showing the error.*

#### Testing

| Test case | Input (start, end) | Expected result | Actual result |
|---|---|---|---|
| Whole array | 1, 100 | 5050 | 5050 |
| Middle range | 10, 20 | 165 | 165 |
| Single element | 50, 50 | 50 | 50 |
| Last element | 100, 100 | 100 | 100 |
| Start too small | 0, 5 | Error | Error |
| End too big | 5, 101 | Error | Error |
| Start after end | 20, 10 | Error | Error |
| Negative start | -3, 4 | Error | Error |

---

## Task 3: Makefile

### What it does
One `Makefile` in the repo root builds every program. `make` on its own builds them all, `make <name>` builds one, and `make clean` removes the build output.

### Key code

```make
PROGRAMS = task1 task1_2 task2_welcome task2_array_sum task2_range_sum
COMMON   = $(SRC)/driver.o $(SRC)/asm_io.o

all: $(PROGRAMS)

$(PROGRAMS): %: $(SRC)/%.o $(COMMON)
	$(CC) $(CFLAGS) $^ -o $@

$(SRC)/%.o: $(SRC)/%.asm $(SRC)/asm_io.inc
	$(ASM) $(ASMFLAGS) $< -o $@
```

### How it works
`all` is the first target, so it is the default. A pattern rule turns any `src/X.asm` into `src/X.o` (`$<` is the `.asm` file, `$@` the `.o` file). A static pattern rule links each program from its own object file plus the shared `driver.o` and `asm_io.o` (`$^` is all the prerequisites). Because make compares file times, it only rebuilds what changed: running `make` twice in a row prints `Nothing to be done for 'all'`. `all` and `clean` are listed as `.PHONY` because they are actions, not files.

One problem I hit: make runs from the repo root, so `%include "asm_io.inc"` failed with `unable to open include file`. I fixed it by adding `-I src/` to the nasm flags. Recipe lines also have to start with a real tab character, or make reports `missing separator`.

![make output](images/makefile.png)
*Screenshot: `make clean`, then `make` building everything, then a second `make` saying nothing to do.*

### Testing

| Test case | Expected result | Actual result |
|---|---|---|
| `make` after `make clean` | All 5 programs built | Built |
| `make` again with no changes | `Nothing to be done for 'all'` | As expected |
| `touch src/task1.asm` then `make` | Only `task1` rebuilt | Only task1 rebuilt |
| `make clean` | All `.o` files and executables removed | Removed |

---

## Reflection

Before this worksheet I had only used high-level languages, where loops and `if` statements are built in. Writing them in assembly showed me that they all come down to compare instructions and jumps, and that the compiler is doing this translation for me in C. The most useful idea was the cdecl calling convention: it explained why every function saves registers, why the result goes in `eax`, and how C and assembly can call each other at all.

The hardest part was reading the user's name, because `asm_io` has no string-reading function. Building it from `read_char` made me think about buffer sizes, and as a cyber security student I made sure a long name can't write past the end of the buffer. A limitation is that `read_int` doesn't report when the user types something that isn't a number, so the value is then unpredictable. With more time I would check the return value of `scanf` to handle that.

Using a Makefile instead of typing four commands per program saved a lot of time and showed me how make decides what to rebuild from file timestamps.

## Acknowledgements

I worked on this on my own. I used an AI assistant (Claude) as a tutor to explain the concepts and to help me write and debug the code. I have gone through all of the code and can explain how it works.
