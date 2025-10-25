CLANG := clang
LLC := llc
ARCH := x86

# Kernel headers path
KERNEL_HEADERS := /lib/modules/$(shell uname -r)/build

# Source files
XDP_SRC := cloudnord_xdp.c
XDP_OBJ := cloudnord_xdp.o

# Compilation flags
CFLAGS := -O2 -g -Wall -Wextra
CLANG_FLAGS := -O2 -target bpf

# Default target
all: $(XDP_OBJ)

# Compile XDP program
$(XDP_OBJ): $(XDP_SRC)
	$(CLANG) $(CLANG_FLAGS) -c $< -o $@

# Clean build artifacts
clean:
	rm -f $(XDP_OBJ)

# Install XDP program
install: $(XDP_OBJ)
	sudo ip link set dev eth0 xdp obj $(XDP_OBJ) sec xdp

# Uninstall XDP program
uninstall:
	sudo ip link set dev eth0 xdp off

# Show XDP program info
show:
	sudo ip link show dev eth0

.PHONY: all clean install uninstall show
