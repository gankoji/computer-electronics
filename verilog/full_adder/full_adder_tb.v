`timescale 1ns / 1ps

module tb_full_adder;

    // 1. Declare inputs as registers and outputs as wires
    reg A;
    reg B;
    reg Cin;
    wire Sum;
    wire Cout;

    // Expected value registers for self-checking
    reg exp_sum;
    reg exp_cout;
    
    // Loop variable and error tracker
    integer i;
    integer errors;

    // 2. Instantiate the Unit Under Test (UUT)
    full_adder uut (
        .A(A),
        .B(B),
        .Cin(Cin),
        .Sum(Sum),
        .Cout(Cout)
    );

    // 3. Test Stimulus and Verification
    initial begin
        // Setup waveform dump (for GTKWave / ModelSim viewing)
        $dumpfile("tb_full_adder.vcd");
        $dumpvars(0, tb_full_adder);

        errors = 0;

        // Print header for the truth table output
        $display("-----------------------------------------------------------------");
        $display(" Time |  A  B Cin | Sum Cout | Expected (Sum Cout) | Status");
        $display("-----------------------------------------------------------------");

        // Iterate through all 8 combinations (000 to 111)
        for (i = 0; i < 8; i = i + 1) begin
            // Assign stimulus
            {A, B, Cin} = i[2:0];

            // Wait for propagation delay
            #10;

            // Compute expected outputs:
            // Sum  = A ^ B ^ Cin
            // Cout = (A & B) | (B & Cin) | (A & Cin)
            exp_sum  = A ^ B ^ Cin;
            exp_cout = (A & B) | (Cin & (A ^ B));

            // Check correctness
            if ((Sum === exp_sum) && (Cout === exp_cout)) begin
                $display("%4t |  %b  %b   %b  |  %b    %b   |         %b    %b       | PASS", 
                         $time, A, B, Cin, Sum, Cout, exp_sum, exp_cout);
            end else begin
                $display("%4t |  %b  %b   %b  |  %b    %b   |         %b    %b       | FAIL", 
                         $time, A, B, Cin, Sum, Cout, exp_sum, exp_cout);
                errors = errors + 1;
            end
        end

        $display("-----------------------------------------------------------------");
        if (errors == 0) begin
            $display(">> SUCCESS: All 8 test cases passed! Truth table fully verified.");
        end else begin
            $display(">> FAILURE: %0d test case(s) failed.", errors);
        end
        $display("-----------------------------------------------------------------");

        // Finish simulation
        $finish;
    end

endmodule
