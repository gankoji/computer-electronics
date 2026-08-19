# ---------------------------------------------------------
# Toolchain & Flags
# ---------------------------------------------------------

SIM        := verilator
LINT       := verilator
LINT_FLAGS := --lint-only -Wall -sv
VIEWER     := surfer

BUILD_DIR ?= build
INCDIRS   := inc include
TOP_MODULE := tb_top
TARGET_BIN := $(BUILD_DIR)/V$(TOP_MODULE)
WAVE_FILE  := $(BUILD_DIR)/dump.fst

# Convert include paths to compiler/lint flags
INC_FLAGS  := $(addprefix -I,$(INCDIRS))
SIM_INCS   := $(addprefix +incdir+,$(INCDIRS))

# ---------------------------------------------------------
# Verilator Flags
# ---------------------------------------------------------
# --binary:     Compiles and links a native binary in one step
# --timing:     Enables SV delays (#10ns, etc.) and fork/join
# --trace-fst:  Enables FST waveform dumping (lighter & faster than VCD)
# -MMD:         Automatically emits .d dependency files for headers
VERILATOR_FLAGS := \
	-sv \
	-Wall \
	--timing \
	--trace-fst \
	--Mdir $(BUILD_DIR) \
	-MMD \
	$(INC_FLAGS)

# ---------------------------------------------------------
# Source Discovery
# ---------------------------------------------------------
SRCS := $(wildcard ./*.sv)
#TB   := tb/tb_top.sv
ALL_SRCS := $(SRCS)

# Generated dependency files live in the build directory
DEPS := $(patsubst \%.sv,$(BUILD_DIR)/%.d,$(notdir$(ALL_SRCS)))

# ---------------------------------------------------------
# Primary Targets
# ---------------------------------------------------------
.PHONY: all lint sim view clean

all: sim

# 1. Compile & Link Native Binary
# Verilator automatically tracks include/header dependencies in $(BUILD_DIR)/*.d
$(TARGET_BIN): $(ALL_SRCS) | $(BUILD_DIR)
	$(SIM) --binary $(VERILATOR_FLAGS) $(ALL_SRCS) -o $(notdir $(TARGET_BIN))

# 2. Run Simulation to generate waveform dump
$(WAVE_FILE): $(TARGET_BIN)
	$(TARGET_BIN)

# 3. Phony Action Shortcuts
lint:
	$(LINT) $(LINT_FLAGS) $(INC_FLAGS) $(ALL_SRCS)

sim: $(WAVE_FILE)

view: $(WAVE_FILE)
	$(VIEWER) $< &

$(BUILD_DIR):
	mkdir -p $@

clean:
	rm -rf $(BUILD_DIR)

# ---------------------------------------------------------
# Include Generated Header Dependencies
# ---------------------------------------------------------
-include $(wildcard $(BUILD_DIR)/*.d)
