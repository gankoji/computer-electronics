module alu_tb;
  logic [7:0] a;
  logic [7:0] b;
  logic       subtract;
  logic [7:0] result;
  logic       carry_out;
  int unsigned expected_value;
  logic        expected_carry;

  alu uut (
    .a         (a),
    .b         (b),
    .subtract  (subtract),
    .result    (result),
    .carry_out (carry_out)
  );

  initial begin
    $dumpfile("build/dump.fst");
    $dumpvars(0, alu_tb);

    // Exercise every 8-bit operand pair for both ALU operations.  For SUB,
    // carry_out is the no-borrow indicator.
    for (int operation = 0; operation < 2; operation++) begin
      for (int a_value = 0; a_value < 256; a_value++) begin
        for (int b_value = 0; b_value < 256; b_value++) begin
          a = a_value[7:0];
          b = b_value[7:0];
          subtract = operation[0];
          #1;

          if (subtract) begin
            expected_value = a_value + 256 - b_value;
            expected_carry = a_value >= b_value;
          end else begin
            expected_value = a_value + b_value;
            expected_carry = expected_value > 255;
          end

          assert (result === expected_value[7:0] &&
                  carry_out === expected_carry)
            else $fatal(1,
                        "FAIL: %s a=%0d b=%0d result=%0d carry=%b expected=%0d/%b",
                        subtract ? "SUB" : "ADD", a_value, b_value,
                        result, carry_out, expected_value[7:0], expected_carry);
        end
      end
    end

    $display("PASS: all 131072 ADD/SUB input combinations");
    $finish;
  end
endmodule
