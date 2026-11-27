AS = nasm
AFLAGS = -isrc/includes/ -f bin
MKDIR = mkdir -p

PATHB = build/
PATHR = release/
SRCB = src/boot/
SRCI = src/includes/
SRCS = src/system/
BIN = $(addprefix $(PATHB),boot.o loader.o kernel.o)
IMAGE = $(PATHR)blonk.image
RUN = qemu-system-i386
CLEANUP = rm -f

.PHONY: clean run

all: $(BIN) $(IMAGE)

$(PATHB)boot.o : $(SRCB)boot.nasm $(SRCI)constants.nasm | $(PATHB)
	$(AS) $(AFLAGS) -o $@ $<

$(PATHB)loader.o : $(SRCB)loader.nasm $(SRCI)constants.nasm | $(PATHB)
	$(AS) $(AFLAGS) -o $@ $<

$(PATHB)kernel.o : $(SRCS)kernel.nasm $(SRCI)constants.nasm | $(PATHB)
	$(AS) $(AFLAGS) -o $@ $<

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
	$(CLEANUP) $(PATHB)*.o
	$(CLEANUP) $(IMAGE)
