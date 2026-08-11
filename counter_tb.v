`timescale 1ns / 1ps

module counter_tb;

    // Inputs to the module (driven as 'reg' in testbench)
    reg clk;
    reg rst_n;
    reg enable;

    // Outputs from the module (monitored as 'wire' in testbench)
    wire [3:0] count;

    // Instantiate the Design Under Test (DUT)
    counter u_counter (
        .clk(clk),
        .rst_n(rst_n),
        .enable(enable),
        .count(count)
    );

    // Clock generator: Toggle every 5ns -> 100MHz clock (period = 10ns)
    always #5 clk = ~clk;

    // Test sequence
    initial begin
        // Setup GTKWave trace dump
        $dumpfile("counter_tb.vcd");
        $dumpvars(0, counter_tb);

        // Initialize signals
        clk    = 0;
        rst_n  = 0; // Assert reset initially
        enable = 0;

        // Hold reset for 15ns, then release it
        #15;
        rst_n = 1;

        // Enable counting for a few clock cycles
        #10;
        enable = 1;

        // Let it count for 80ns (8 clock cycles)
        #80;

        // Pause counting
        enable = 0;
        #20;

        // Resume counting for 30ns
        enable = 1;
        #30;

        // Finish simulation
        $display("Simulation complete!");
        $finish;
    end

endmodule
