module register_tb;
  logic       clock;
  logic       clear;
  logic       write;
  logic       enable_output;
  logic [7:0] data_in;
  tri   [7:0] data_out;
  logic [7:0] data_value;

  register uut (
    .clock         (clock),
    .clear         (clear),
    .write         (write),
    .enable_output (enable_output),
    .data_in       (data_in),
    .data_out      (data_out),
    .data_value    (data_value)
  );

  initial begin
    $dumpfile("build/dump.fst");
    $dumpvars(0, register_tb);

    clock = 1'b0;
    clear = 1'b1;
    write = 1'b0;
    enable_output = 1'b0;
    data_in = 8'h00;

    // Disabled output must not drive the bus, including while clearing.
    #1;
    assert (data_out === 8'bz)
      else $fatal(1, "FAIL: disabled output is not high impedance");

    // Synchronous clear occurs on the rising edge.
    #4 clock = 1'b1;
    #1;
    assert (data_out === 8'bz)
      else $fatal(1, "FAIL: clear test unexpectedly drove disabled output");

    clock = 1'b0;
    clear = 1'b0;
    enable_output = 1'b1;
    #1;
    assert (data_out === 8'h00)
      else $fatal(1, "FAIL: clear did not store 0, got %h", data_out);

    // Write captures Data In on a rising edge.
    data_in = 8'hA5;
    write = 1'b1;
    #4 clock = 1'b1;
    #1;
    assert (data_out === 8'hA5)
      else $fatal(1, "FAIL: write did not capture A5, got %h", data_out);

    // Data must hold when Write is low, even across a rising edge.
    clock = 1'b0;
    write = 1'b0;
    data_in = 8'h3C;
    #4 clock = 1'b1;
    #1;
    assert (data_out === 8'hA5)
      else $fatal(1, "FAIL: register changed without Write, got %h", data_out);

    // Data must also hold when Write is high but there is no rising edge.
    clock = 1'b0;
    write = 1'b1;
    data_in = 8'h5A;
    #1;
    assert (data_out === 8'hA5)
      else $fatal(1, "FAIL: register changed without a clock edge, got %h", data_out);

    // Clear has priority over Write on the same rising edge.
    clear = 1'b1;
    #4 clock = 1'b1;
    #1;
    assert (data_out === 8'h00)
      else $fatal(1, "FAIL: Clear did not take priority over Write, got %h", data_out);

    // Disabling the output must not alter the stored value.
    clock = 1'b0;
    clear = 1'b0;
    write = 1'b0;
    enable_output = 1'b0;
    #1;
    assert (data_out === 8'bz)
      else $fatal(1, "FAIL: output disable did not produce high impedance");

    enable_output = 1'b1;
    #1;
    assert (data_out === 8'h00)
      else $fatal(1, "FAIL: disabling output changed stored value, got %h", data_out);
    assert (data_value === 8'h00)
      else $fatal(1, "FAIL: stored data value is not 00, got %h", data_value);

    $display("PASS: register clear, write, hold, priority, and tri-state behavior");
    $finish;
  end
endmodule
