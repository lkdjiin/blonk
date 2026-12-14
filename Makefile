AS = nasm
CC = i686-elf-gcc
LINK = i686-elf-ld
AFLAGS = -isrc/includes/ -f bin
A32FLAGS = -isrc/includes/ -f elf32
CFLAGS = -Isrc/includes -ffreestanding -fno-pie -fno-asynchronous-unwind-tables -m32 -Wall -Wextra -Werror
MKDIR = mkdir -p

PATHB = build/
PATHR = release/
SRCB = src/boot/
SRCD = src/drivers/
SRCI = src/includes/
SRCS = src/system/
BIN = $(addprefix $(PATHB),boot.o loader.o kernel.elf)
IMAGE = $(PATHR)blonk.image
RUN = qemu-system-i386
CLEANUP = rm -f

.PHONY: clean run

all: $(BIN) $(IMAGE)

$(PATHB)boot.o : $(SRCB)boot.nasm $(SRCI)constants.nasm | $(PATHB)
	$(AS) $(AFLAGS) -o $@ $<

$(PATHB)loader.o : $(SRCB)loader.nasm $(SRCI)constants.nasm | $(PATHB)
	$(AS) $(AFLAGS) -o $@ $<

$(PATHB)kernal.o : $(SRCS)kernal.nasm $(SRCI)constants.nasm | $(PATHB)
	$(AS) $(A32FLAGS) -o $@ $<

$(PATHB)console.o : $(SRCD)console.c $(SRCI)console.h | $(PATHB)
	$(CC) $(CFLAGS) -c $< -o $(PATHB)console.o

$(PATHB)ports.o : $(SRCD)ports.c $(SRCI)ports.h | $(PATHB)
	$(CC) $(CFLAGS) -c $< -o $(PATHB)ports.o

$(PATHB)idt.o : $(SRCS)idt.c $(SRCI)idt.h | $(PATHB)
	$(CC) $(CFLAGS) -c $< -o $(PATHB)idt.o

$(PATHB)keyboard.o : $(SRCD)keyboard.c $(SRCI)keyboard.h | $(PATHB)
	$(CC) $(CFLAGS) -c $< -o $(PATHB)keyboard.o

$(PATHB)kernel.o : $(SRCS)kernel.c | $(PATHB)
	$(CC) $(CFLAGS) -c $< -o $(PATHB)kernel.o

$(PATHB)kernel.elf : $(PATHB)kernel.o $(PATHB)console.o $(PATHB)ports.o $(PATHB)idt.o $(PATHB)kernal.o $(PATHB)keyboard.o
	$(LINK) -T src/link.ld -o $@ $(PATHB)kernel.o $(PATHB)console.o $(PATHB)ports.o $(PATHB)idt.o $(PATHB)kernal.o $(PATHB)keyboard.o

$(IMAGE): $(BIN) | $(PATHR)
	cat $(BIN) > $(IMAGE)
	@echo " "
	@ls -hog --time-style=long-iso $(IMAGE) | awk '{print "  ",$$NF,"*",$$3,"*",$$5}'
	@echo " "

$(PATHB) :
	$(MKDIR) $(PATHB)

$(PATHR) :
	$(MKDIR) $(PATHR)

run: $(IMAGE)
	$(RUN) -hda $(IMAGE)

clean :
	$(CLEANUP) $(PATHB)*.*
	$(CLEANUP) $(IMAGE)
