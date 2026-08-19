// SAP-1 control section: sequencer, instruction decoder, and control matrix.
module control_unit (
  input  logic       clock,
  input  logic       clear,
  input  logic       enable,
  input  logic [3:0] opcode,
  output logic [5:0] timing,
  output logic       halt,
  output logic       pc_enable_output,
  output logic       pc_increment,
  output logic       mar_write,
  output logic       ram_enable_output,
  output logic       ir_write,
  output logic       ir_enable_output,
  output logic       accumulator_write,
  output logic       accumulator_enable_output,
  output logic       b_write,
  output logic       alu_enable_output,
  output logic       alu_subtract,
  output logic       output_write
);
  logic is_lda;
  logic is_add;
  logic is_sub;
  logic is_out;
  logic is_hlt;

  instruction_decoder decoder (
    .opcode (opcode),
    .is_lda (is_lda),
    .is_add (is_add),
    .is_sub (is_sub),
    .is_out (is_out),
    .is_hlt (is_hlt)
  );

  assign halt = is_hlt;

  ring_counter sequencer (
    .clock  (clock),
    .clear  (clear),
    .enable (enable),
    .halt   (halt),
    .timing (timing)
  );

  control_matrix matrix (
    .timing                       (timing),
    .is_lda                       (is_lda),
    .is_add                       (is_add),
    .is_sub                       (is_sub),
    .is_out                       (is_out),
    .pc_enable_output             (pc_enable_output),
    .pc_increment                (pc_increment),
    .mar_write                    (mar_write),
    .ram_enable_output           (ram_enable_output),
    .ir_write                     (ir_write),
    .ir_enable_output             (ir_enable_output),
    .accumulator_write            (accumulator_write),
    .accumulator_enable_output    (accumulator_enable_output),
    .b_write                      (b_write),
    .alu_enable_output            (alu_enable_output),
    .alu_subtract                 (alu_subtract),
    .output_write                 (output_write)
  );
endmodule
