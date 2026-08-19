// Complete SAP-1 computer datapath and control integration.
//
// program_mode is a simulation/programming-mode interface. While it is high,
// the CPU sequencer is held at its current timing state, CPU bus drivers are
// disabled, and program writes go directly to RAM.
module computer (
  input  logic       clock,
  input  logic       clear,
  input  logic       program_mode,
  input  logic       program_write,
  input  logic [3:0] program_address,
  input  logic [7:0] program_data,
  output logic       halted,
  output logic [5:0] timing,
  output tri   [7:0] bus,
  output logic [3:0] pc_value,
  output logic [7:0] mar_value,
  output logic [7:0] instruction_value,
  output logic [7:0] accumulator_value,
  output logic [7:0] b_value,
  output logic [7:0] output_value
);
  logic [3:0] opcode;
  logic [7:0] alu_result;
  /* verilator lint_off UNUSEDSIGNAL */
  logic       alu_carry;
  /* verilator lint_on UNUSEDSIGNAL */
  logic       control_halt;

  logic pc_enable_output;
  logic pc_increment;
  logic mar_write;
  logic ram_enable_output;
  logic ir_write;
  logic ir_enable_output;
  logic accumulator_write;
  logic accumulator_enable_output;
  logic b_write;
  logic alu_enable_output;
  logic alu_subtract;
  logic output_write;

  /* verilator lint_off UNUSEDSIGNAL */
  tri [7:0] unused_b_bus_output;
  /* verilator lint_on UNUSEDSIGNAL */

  wire execute_enable = !program_mode;

  program_counter pc (
    .clock         (clock),
    .clear         (clear),
    .increment     (execute_enable && pc_increment),
    .enable_output (execute_enable && pc_enable_output),
    .value         (pc_value),
    .data_out      (bus)
  );

  instruction_register ir (
    .clock         (clock),
    .clear         (clear),
    .write         (execute_enable && ir_write),
    .enable_output (execute_enable && ir_enable_output),
    .data_in       (bus),
    .opcode        (opcode),
    .value         (instruction_value),
    .data_out      (bus)
  );

  ram memory (
    .clock           (clock),
    .clear           (clear),
    .mar_write       (execute_enable && mar_write),
    .ram_write       (1'b0),
    .enable_output   (execute_enable && ram_enable_output),
    .data_in         (bus),
    .data_out        (bus),
    .mar_value       (mar_value),
    .program_mode    (program_mode),
    .program_write   (program_write),
    .program_address (program_address),
    .program_data    (program_data)
  );

  register accumulator (
    .clock         (clock),
    .clear         (clear),
    .write         (execute_enable && accumulator_write),
    .enable_output (execute_enable && accumulator_enable_output),
    .data_in       (bus),
    .data_out      (bus),
    .data_value    (accumulator_value)
  );

  register b_register (
    .clock         (clock),
    .clear         (clear),
    .write         (execute_enable && b_write),
    .enable_output (1'b0),
    .data_in       (bus),
    .data_out      (unused_b_bus_output),
    .data_value    (b_value)
  );

  alu arithmetic_logic_unit (
    .a         (accumulator_value),
    .b         (b_value),
    .subtract  (alu_subtract),
    .result    (alu_result),
    .carry_out (alu_carry)
  );

  assign bus = (execute_enable && alu_enable_output) ? alu_result : 8'bz;

  output_register output_latch (
    .clock     (clock),
    .clear     (clear),
    .write     (execute_enable && output_write),
    .data_in   (bus),
    .value     (output_value)
  );

  control_unit controls (
    .clock                       (clock),
    .clear                       (clear),
    .enable                      (execute_enable),
    .opcode                      (opcode),
    .timing                      (timing),
    .halt                        (control_halt),
    .pc_enable_output            (pc_enable_output),
    .pc_increment                (pc_increment),
    .mar_write                   (mar_write),
    .ram_enable_output           (ram_enable_output),
    .ir_write                    (ir_write),
    .ir_enable_output            (ir_enable_output),
    .accumulator_write           (accumulator_write),
    .accumulator_enable_output   (accumulator_enable_output),
    .b_write                     (b_write),
    .alu_enable_output           (alu_enable_output),
    .alu_subtract                (alu_subtract),
    .output_write                (output_write)
  );

  assign halted = execute_enable && control_halt;
endmodule
