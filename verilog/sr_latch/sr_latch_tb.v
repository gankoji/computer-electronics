`timescale 1ns / 1ps

module sr_latch_tb;

    // Testbench signals
    reg  S;
    reg  R;
    wire Q;

    // Instantiate the SR Latch
    memory_bit u_sr_latch (
        .S(S),
        .I(R),
        .O(Q)
    );

    initial begin
        // Setup GTKWave trace dump
        $dumpfile("sr_latch_tb.vcd");
        $dumpvars(0, sr_latch_tb);

        // Print header for terminal monitoring
        $display("Time\tS\tR\tQ\tQn");
        $monitor("%0tns\t%b\t%b\t%b", $time, S, R, Q);

        // 1. Initial State: Hold / Unknown (S=0, R=0)
        S = 0; R = 0;
        #10;

        // 2. Set State: (S=1, R=0) -> Q should become 1
        S = 1; R = 0;
        #10;

        // 3. Hold State: (S=0, R=0) -> Q should remain 1
        S = 0; R = 0;
        #10;

        // 4. Reset State: (S=0, R=1) -> Q should become 0
        S = 0; R = 1;
        #10;

        // 5. Hold State: (S=0, R=0) -> Q should remain 0
        S = 0; R = 0;
        #10;

        // 6. Invalid / Forbidden State: (S=1, R=1) -> Both Q and Qn driven to 0
        S = 1; R = 1;
        #10;

        // 7. Transition out of Invalid State directly to Hold (S=0, R=0)
        // Note: In real physical gates, this causes race conditions/metastability!
        S = 0; R = 0;
        #10;

        $display("Simulation complete!");
        $finish;
    end

endmodule
