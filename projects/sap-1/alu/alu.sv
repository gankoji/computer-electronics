// 8-bit SAP-1 arithmetic and logic unit.
//
// The SAP-1 only needs addition and subtraction.  Subtraction is performed
// as A + (~B) + 1, so carry_out is the normal adder carry.  During SUB this
// carry is therefore 1 when the subtraction did not borrow.
module alu (
  input  logic [7:0] a,
  input  logic [7:0] b,
  input  logic       subtract,
  output logic [7:0] result,
  output logic       carry_out
);
  logic [7:0] b_operand;
  logic [8:0] extended_result;

  always_comb begin
    b_operand = b ^ {8{subtract}};
    extended_result = {1'b0, a} + {1'b0, b_operand} + subtract;
    result = extended_result[7:0];
    carry_out = extended_result[8];
  end
endmodule
