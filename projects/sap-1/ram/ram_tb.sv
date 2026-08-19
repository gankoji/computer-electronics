module ram_tb;
  logic       clock;
  logic       clear;
  logic       mar_write;
  logic       ram_write;
  logic       enable_output;
  logic [7:0] data_in;
  tri   [7:0] data_out;
  logic [7:0] mar_value;

  ram uut (
    .clock         (clock),
    .clear         (clear),
    .mar_write     (mar_write),
    .ram_write     (ram_write),
    .enable_output (enable_output),
    .data_in       (data_in),
    .data_out      (data_out),
    .mar_value     (mar_value),
    .program_mode  (1'b0),
    .program_write (1'b0),
    .program_address (4'b0),
    .program_data  (8'b0)
  );

  initial begin
    $dumpfile("build/dump.fst");
    $dumpvars(0, ram_tb);

    clock = 1'b0;
    clear = 1'b1;
    mar_write = 1'b0;
    ram_write = 1'b0;
    enable_output = 1'b0;
    data_in = 8'h00;

    // Clear is synchronous and a disabled RAM must not drive the bus.
    #1;
    assert (data_out === 8'bz)
      else $fatal(1, "FAIL: disabled RAM output is not high impedance");
    #4 clock = 1'b1;
    #1;
    assert (data_out === 8'bz)
      else $fatal(1, "FAIL: clear unexpectedly drove disabled RAM output");

    // Load MAR with address 3.
    clock = 1'b0;
    clear = 1'b0;
    mar_write = 1'b1;
    data_in = 8'h03;
    #4 clock = 1'b1;
    #1;
    clock = 1'b0;
    mar_write = 1'b0;

    // Write A5 to memory address 3.
    ram_write = 1'b1;
    data_in = 8'hA5;
    #4 clock = 1'b1;
    #1;
    assert (data_out === 8'bz)
      else $fatal(1, "FAIL: RAM write drove the bus while output was disabled");

    // Read back address 3.
    clock = 1'b0;
    ram_write = 1'b0;
    enable_output = 1'b1;
    #1;
    assert (data_out === 8'hA5)
      else $fatal(1, "FAIL: address 3 read returned %h instead of A5", data_out);

    // Load MAR with address 7 and confirm the other location is still zero.
    clock = 1'b0;
    enable_output = 1'b0;
    mar_write = 1'b1;
    data_in = 8'h07;
    #4 clock = 1'b1;
    #1;
    clock = 1'b0;
    mar_write = 1'b0;
    enable_output = 1'b1;
    #1;
    assert (data_out === 8'h00)
      else $fatal(1, "FAIL: unwritten address 7 returned %h", data_out);

    // Write 5A to address 7 and verify it.
    clock = 1'b0;
    enable_output = 1'b0;
    ram_write = 1'b1;
    data_in = 8'h5A;
    #4 clock = 1'b1;
    #1;
    clock = 1'b0;
    ram_write = 1'b0;
    enable_output = 1'b1;
    #1;
    assert (data_out === 8'h5A)
      else $fatal(1, "FAIL: address 7 read returned %h instead of 5A", data_out);

    // If MAR write and RAM write coincide, RAM uses the old MAR address.
    // At this point MAR is 7; A3 is written to address 7 while MAR becomes 3.
    clock = 1'b0;
    enable_output = 1'b0;
    mar_write = 1'b1;
    ram_write = 1'b1;
    data_in = 8'hA3;
    #4 clock = 1'b1;
    #1;
    clock = 1'b0;
    mar_write = 1'b0;
    ram_write = 1'b0;
    enable_output = 1'b1;
    #1;
    assert (data_out === 8'hA5)
      else $fatal(1, "FAIL: same-edge MAR write did not update the read address, got %h", data_out);

    // Address 7 received A3, while address 3's original value remains intact.
    clock = 1'b0;
    enable_output = 1'b0;
    mar_write = 1'b1;
    data_in = 8'h07;
    #4 clock = 1'b1;
    #1;
    clock = 1'b0;
    mar_write = 1'b0;
    enable_output = 1'b1;
    #1;
    assert (data_out === 8'hA3)
      else $fatal(1, "FAIL: same-edge RAM write did not use old address 7, got %h", data_out);
    assert (mar_value === 8'h07)
      else $fatal(1, "FAIL: MAR value is not 07, got %h", mar_value);

    // Disabling output must return the bus to high impedance.
    enable_output = 1'b0;
    #1;
    assert (data_out === 8'bz)
      else $fatal(1, "FAIL: RAM output disable did not produce high impedance");

    $display("PASS: RAM clear, MAR, decoder, read, write, hold, and tri-state behavior");
    $finish;
  end
endmodule
