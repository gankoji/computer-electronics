// Hardwired SAP-1 control matrix.
//
// Every output is active-high in this project.  The original SAP-1 hardware
// names several load signals as active-low; those signals are represented
// here in their positive behavioral form (for example, mar_write rather than
// LM-bar) so they connect directly to our register and RAM modules.
module control_matrix (
  input  logic [5:0] timing,
  input  logic       is_lda,
  input  logic       is_add,
  input  logic       is_sub,
  input  logic       is_out,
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
  always_comb begin
    // Safe default: no register writes and no bus driver enabled.
    pc_enable_output = 1'b0;
    pc_increment = 1'b0;
    mar_write = 1'b0;
    ram_enable_output = 1'b0;
    ir_write = 1'b0;
    ir_enable_output = 1'b0;
    accumulator_write = 1'b0;
    accumulator_enable_output = 1'b0;
    b_write = 1'b0;
    alu_enable_output = 1'b0;
    alu_subtract = 1'b0;
    output_write = 1'b0;

    // Common fetch cycle.
    if (timing[0]) begin // T1: MAR <- PC
      pc_enable_output = 1'b1;
      mar_write = 1'b1;
    end
    if (timing[1]) begin // T2: PC <- PC + 1
      pc_increment = 1'b1;
    end
    if (timing[2]) begin // T3: IR <- RAM[MAR]
      ram_enable_output = 1'b1;
      ir_write = 1'b1;
    end

    // Instruction-specific execution cycle.
    if (timing[3] && (is_lda || is_add || is_sub)) begin
      // MAR <- IR[3:0]
      ir_enable_output = 1'b1;
      mar_write = 1'b1;
    end

    if (timing[4] && is_lda) begin
      // A <- RAM[MAR]
      ram_enable_output = 1'b1;
      accumulator_write = 1'b1;
    end

    if (timing[4] && (is_add || is_sub)) begin
      // B <- RAM[MAR]
      ram_enable_output = 1'b1;
      b_write = 1'b1;
    end

    if (timing[5] && (is_add || is_sub)) begin
      // A <- A +/- B
      alu_enable_output = 1'b1;
      accumulator_write = 1'b1;
      alu_subtract = is_sub;
    end

    if (timing[3] && is_out) begin
      // OUT <- A
      accumulator_enable_output = 1'b1;
      output_write = 1'b1;
    end
  end
endmodule
