// SAP-1 output register.  It captures the bus but never drives the bus.
module output_register (
  input  logic       clock,
  input  logic       clear,
  input  logic       write,
  input  logic [7:0] data_in,
  output logic [7:0] value
);
  /* verilator lint_off UNUSEDSIGNAL */
  tri [7:0] unused_bus_output;
  /* verilator lint_on UNUSEDSIGNAL */

  register storage (
    .clock         (clock),
    .clear         (clear),
    .write         (write),
    .enable_output (1'b1),
    .data_in       (data_in),
    .data_out      (unused_bus_output),
    .data_value    (value)
  );
endmodule
