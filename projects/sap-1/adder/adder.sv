module adder (
  input reg[7:0] a,
  input reg[7:0] b,
  output reg[7:0] s,
  output reg cout
);

  wire c[7:0];
  full_adder add0(a[0], b[0], 1'b0, s[0], c[0]);
  full_adder add1(a[1], b[1], c[0], s[1], c[1]);
  full_adder add2(a[2], b[2], c[1], s[2], c[2]);
  full_adder add3(a[3], b[3], c[2], s[3], c[3]);
  full_adder add4(a[4], b[4], c[3], s[4], c[4]);
  full_adder add5(a[5], b[5], c[4], s[5], c[5]);
  full_adder add6(a[6], b[6], c[5], s[6], c[6]);
  full_adder add7(a[7], b[7], c[6], s[7], cout);
endmodule
