// Decode the instruction register's four-bit opcode.
//
// SAP-1 opcodes:
//   0: LDA, 1: ADD, 2: SUB, E: OUT, F: HLT
// All other opcodes are intentionally invalid and produce no instruction
// select.  The control matrix will therefore perform only the common fetch.
module instruction_decoder (
  input  logic [3:0] opcode,
  output logic is_lda,
  output logic is_add,
  output logic is_sub,
  output logic is_out,
  output logic is_hlt
);
  always_comb begin
    is_lda = 1'b0;
    is_add = 1'b0;
    is_sub = 1'b0;
    is_out = 1'b0;
    is_hlt = 1'b0;

    case (opcode)
      4'h0: is_lda = 1'b1;
      4'h1: is_add = 1'b1;
      4'h2: is_sub = 1'b1;
      4'hE: is_out = 1'b1;
      4'hF: is_hlt = 1'b1;
      default: ;
    endcase
  end
endmodule
