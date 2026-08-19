module adder_tb;
	reg[7:0] a;
	reg[7:0] b;

	wire[7:0] sum;
	wire     cout;

	adder uut (
		.a       (a),
		.b       (b),
		.s     (sum),
		.cout (cout)
	);

	initial begin
		$dumpfile("build/dump.fst");
		$dumpvars(0, adder_tb);
		// Initialize Inputs
       a = 0; b = 0;

      // Wait 100 ns for global reset to finish
       #100;

      // Add 8'd10 + 8'd20
       a = 8'd10;
       b = 8'd20;
       #100;
			assert (sum === 8'd30 && cout === 1'b0)
				$display("PASS. 10+20=30");
				else $error("FAIL: 10+20 not 30!");

      // Add 8'd255 + 8'd1 (Overflow test)
       a = 8'd255;
       b = 8'd1;
       #100;
			assert (sum === 8'd0 && cout === 1'b1)
				$display("PASS. 255+1=0 with carry");
				else $error("FAIL: Overflow case!");

      // Add 8'd100 + 8'd100
       a = 8'd100;
       b = 8'd100;
       #100;
			assert (sum === 8'd200 && cout === 1'b0)
				$display("PASS. 100+100=200");
				else $error("FAIL: 100+100 not 200!");

      // Finish simulation
       $display("Simulation Complete");
       $finish;
    end

    // Monitor output
    initial begin
        $monitor("Time=%0t | A=%d, B=%d, => Sum=%d, Cout=%b",
                 $time, a, b, sum, cout);
    end
endmodule
