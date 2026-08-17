`timescale 1ns/1ps 
// Gate-Level SR Latch built with cross-coupled NOR gates
module memory_bit (
    input  wire S,   // Set
    input  wire I,   // Input
    output wire O   // Main output
);

    wire a, b, c;

    // Cross-coupled NOR gates
    assign #1 a  = ~(S & I);
    assign #1 b  = ~(a & S);
    assign #1 c  = ~(b & O);
    assign #1 O  = ~(a & c);

endmodule
