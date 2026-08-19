// One-hot 4-to-16 decoder for the SAP-1 memory address.
module decoder_4to16 (
  input  logic [3:0]  address,
  output logic [15:0] select
);
  always_comb begin
    select = 16'b0;
    case (address)
      4'h0: select[0]  = 1'b1;
      4'h1: select[1]  = 1'b1;
      4'h2: select[2]  = 1'b1;
      4'h3: select[3]  = 1'b1;
      4'h4: select[4]  = 1'b1;
      4'h5: select[5]  = 1'b1;
      4'h6: select[6]  = 1'b1;
      4'h7: select[7]  = 1'b1;
      4'h8: select[8]  = 1'b1;
      4'h9: select[9]  = 1'b1;
      4'hA: select[10] = 1'b1;
      4'hB: select[11] = 1'b1;
      4'hC: select[12] = 1'b1;
      4'hD: select[13] = 1'b1;
      4'hE: select[14] = 1'b1;
      4'hF: select[15] = 1'b1;
      default: select = 16'b0;
    endcase
  end
endmodule
