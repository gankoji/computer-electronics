# Toolchain and simulation settings.
SIM         := verilator
VIEWER      := surfer
BUILD_DIR   ?= build
TOP_MODULE  := computer_tb
TARGET_BIN  := $(BUILD_DIR)/V$(TOP_MODULE)
WAVE_FILE   := $(BUILD_DIR)/dump.fst

VERISTONE_REPO := https://github.com/benjaminwp18/veristone.git
VERISTONE_REV  := 698e826455f92231f72e9ee08182450dff36ea0c
VERISTONE_DIR  ?= ../build/veristone
VERISTONE_BIN  := $(VERISTONE_DIR)/target/release/veristone
VERISTONE_PATCH := ../tools/veristone-read-systemverilog.patch
REDSTONE_SOURCE := $(abspath veristone_source.sv)

VERILATOR_FLAGS := \
	-sv \
	-Wall \
	--timing \
	--trace-fst \
	--Mdir $(BUILD_DIR) \
	-MMD

# Homebrew's lz4 headers are not on clang's default include path on macOS;
# Verilator needs them when compiling FST tracing support.
LZ4_PREFIX := $(shell brew --prefix lz4 2>/dev/null)
ifneq ($(LZ4_PREFIX),)
VERILATOR_FLAGS += -CFLAGS "-I$(LZ4_PREFIX)/include" -LDFLAGS "-L$(LZ4_PREFIX)/lib -llz4"
endif

SRCS := \
	./program_counter.sv \
	./instruction_register.sv \
	./output_register.sv \
	./computer.sv \
	./computer_tb.sv \
	../register/register.sv \
	../ram/decoder_4to16.sv \
	../ram/ram.sv \
	../alu/alu.sv \
	../control/ring_counter.sv \
	../control/instruction_decoder.sv \
	../control/control_matrix.sv \
	../control/control_unit.sv

.PHONY: all lint sim view redstone clean

all: sim

$(TARGET_BIN): $(SRCS) | $(BUILD_DIR)
	$(SIM) --binary $(VERILATOR_FLAGS) --top-module $(TOP_MODULE) $(SRCS) -o $(notdir $(TARGET_BIN))

$(WAVE_FILE): $(TARGET_BIN)
	$(TARGET_BIN)

lint:
	$(SIM) --lint-only -Wall -sv --top-module $(TOP_MODULE) $(SRCS)

sim: $(WAVE_FILE)

# Fetch and build a pinned Veristone checkout. The local patch enables
# SystemVerilog/includes and uses a scalable placement setup for this design.
$(VERISTONE_DIR)/.patched:
	mkdir -p $(dir $@)
	git clone $(VERISTONE_REPO) $(VERISTONE_DIR)
	git -C $(VERISTONE_DIR) checkout $(VERISTONE_REV)
	git -C $(VERISTONE_DIR) apply $(abspath $(VERISTONE_PATCH))
	cp $(abspath ../tools/dff_gate.nbt) $(VERISTONE_DIR)/res/logic_datapack/data/logic/structure/dff_gate.nbt
	touch $@

$(VERISTONE_BIN): $(VERISTONE_DIR)/.patched
	cargo build --release --manifest-path $(VERISTONE_DIR)/Cargo.toml

redstone: $(VERISTONE_BIN)
	cd $(VERISTONE_DIR) && cargo run --release --bin veristone -- -s $(REDSTONE_SOURCE)

view: $(WAVE_FILE)
	$(VIEWER) $< &

$(BUILD_DIR):
	mkdir -p $@

clean:
	rm -rf $(BUILD_DIR)

-include $(wildcard $(BUILD_DIR)/*.d)
