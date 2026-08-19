// 8-bit SAP-1 register with a tri-state bus output.
//
// Clear is synchronous, active-high, and has priority over Write.  The
// register changes only on a rising clock edge.  When Enable Output is low,
// Data Out is high impedance so other registers can drive the bus.
module register (
  input  logic       clock,
  input  logic       clear,
  input  logic       write,
  input  logic       enable_output,
  input  logic [7:0] data_in,
  output tri   [7:0] data_out,
  output logic [7:0] data_value
);
  logic [7:0] data;

  always_ff @(posedge clock) begin
    if (clear) begin
      data <= 8'b0;
    end else if (write) begin
      data <= data_in;
    end
  end

  assign data_value = data;
  assign data_out = enable_output ? data : 8'bz;
endmodule
