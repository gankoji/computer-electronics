module full_adder (
    input  tri A,
    input  tri B,
    input  tri Cin,
    output tri Sum,
    output tri Cout
);

  // A B Cin Sum Cout
  // 0 0 0 0 0
  // 0 0 1 1 0
  // 0 1 0 1 0
  // 0 1 1 0 1
  // 1 0 0 1 0
  // 1 0 1 0 1
  // 1 1 0 0 1
  // 1 1 1 1 1
  assign Sum = (A ^ B) ^ Cin;
  assign Cout = (A*B) + (Cin*(A ^ B));
endmodule
