# Makefile for Worksheet 1
# Every recipe line below MUST start with a real TAB character, not spaces.

SRC      = src
ASM      = nasm
# -f elf = 32-bit ELF object files; -I tells nasm where to find asm_io.inc
ASMFLAGS = -f elf -I $(SRC)/
CC       = gcc
# -m32 = build 32-bit code on the 64-bit server
CFLAGS   = -m32

# every executable this worksheet produces
PROGRAMS = task1 task1_2 task2_welcome task2_array_sum task2_range_sum

# object files that every program needs
COMMON   = $(SRC)/driver.o $(SRC)/asm_io.o

# default target: "make" on its own builds everything
all: $(PROGRAMS)

# static pattern rule: for each program P, link src/P.o with the common objects
# $^ = all prerequisites, $@ = the target name
$(PROGRAMS): %: $(SRC)/%.o $(COMMON)
	$(CC) $(CFLAGS) $^ -o $@

# assemble any .asm file into a .o file
# $< = the first prerequisite (the .asm file)
$(SRC)/%.o: $(SRC)/%.asm $(SRC)/asm_io.inc
	$(ASM) $(ASMFLAGS) $< -o $@

# compile the C driver
$(SRC)/driver.o: $(SRC)/driver.c
	$(CC) $(CFLAGS) -c $< -o $@

# remove everything make built (and programs built by hand inside src/)
clean:
	rm -f $(PROGRAMS) $(addprefix $(SRC)/,$(PROGRAMS)) $(SRC)/*.o

# all and clean are actions, not files
.PHONY: all clean
