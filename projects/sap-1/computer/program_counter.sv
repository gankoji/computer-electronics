// Four-bit SAP-1 program counter with an 8-bit bus output.
module program_counter (
  input  logic       clock,
  input  logic       clear,
  input  logic       increment,
  input  logic       enable_output,
  output logic [3:0] value,
  output tri   [7:0] data_out
);
  always_ff @(posedge clock) begin
    if (clear) begin
      value <= 4'b0;
    end else if (increment) begin
      value <= value + 4'b0001;
    end
  end

  assign data_out = enable_output ? {4'b0, value} : 8'bz;
endmodule
