# Toolchain and simulation settings.
SIM         := verilator
VIEWER      := surfer
BUILD_DIR   ?= build
TOP_MODULE  := control_unit_tb
TARGET_BIN  := $(BUILD_DIR)/V$(TOP_MODULE)
WAVE_FILE   := $(BUILD_DIR)/dump.fst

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

SRCS := ./ring_counter.sv ./instruction_decoder.sv ./control_matrix.sv ./control_unit.sv ./control_unit_tb.sv

.PHONY: all lint sim view clean

all: sim

$(TARGET_BIN): $(SRCS) | $(BUILD_DIR)
	$(SIM) --binary $(VERILATOR_FLAGS) --top-module $(TOP_MODULE) $(SRCS) -o $(notdir $(TARGET_BIN))

$(WAVE_FILE): $(TARGET_BIN)
	$(TARGET_BIN)

lint:
	$(SIM) --lint-only -Wall -sv --top-module $(TOP_MODULE) $(SRCS)

sim: $(WAVE_FILE)

view: $(WAVE_FILE)
	$(VIEWER) $< &

$(BUILD_DIR):
	mkdir -p $@

clean:
	rm -rf $(BUILD_DIR)

-include $(wildcard $(BUILD_DIR)/*.d)
