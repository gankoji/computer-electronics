// SAP-1 instruction register.
//
// The complete instruction is captured from the bus.  Only the operand
// nibble is placed back on the bus during execution; the opcode nibble is
// exposed directly to the control unit.
module instruction_register (
  input  logic       clock,
  input  logic       clear,
  input  logic       write,
  input  logic       enable_output,
  input  logic [7:0] data_in,
  output logic [3:0] opcode,
  output logic [7:0] value,
  output tri   [7:0] data_out
);
  always_ff @(posedge clock) begin
    if (clear) begin
      value <= 8'b0;
    end else if (write) begin
      value <= data_in;
    end
  end

  assign opcode = value[7:4];
  assign data_out = enable_output ? {4'b0, value[3:0]} : 8'bz;
endmodule
