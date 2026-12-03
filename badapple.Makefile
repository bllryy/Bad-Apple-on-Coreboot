include ../libpayload/.config
include ../libpayload/build/xcompile

ARCH-$(CONFIG_LP_ARCH_X86) := x86_32

CC := $(CC_$(ARCH-y))
LIBPAYLOAD_DIR := ../libpayload/install/libpayload
XCC := CC="$(CC)" $(LIBPAYLOAD_DIR)/bin/lpgcc
CFLAGS := -fno-builtin -Wall -Werror -Os
TARGET := badapple
OBJS := $(TARGET).o

all: $(TARGET).elf

$(TARGET).elf: $(OBJS)
	$(XCC) -o $@ $(OBJS)

%.o: %.c
	$(XCC) $(CFLAGS) -c -o $@ $<

clean:
	rm -f $(TARGET).elf *.o
