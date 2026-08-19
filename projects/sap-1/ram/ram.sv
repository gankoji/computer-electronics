module ram (
  input  logic       clock,
  input  logic       clear,
  input  logic       mar_write,
  input  logic       ram_write,
  input  logic       enable_output,
  input  logic [7:0] data_in,
  output tri   [7:0] data_out,
  output logic [7:0] mar_value,
  input  logic       program_mode,
  input  logic       program_write,
  input  logic [3:0] program_address,
  input  logic [7:0] program_data
);
  // The MAR is physically 8 bits, but only its low nibble addresses RAM.
  /* verilator lint_off UNUSEDSIGNAL */
  tri   [7:0] mar_data;
  /* verilator lint_on UNUSEDSIGNAL */
  logic [15:0] memory_select;
  logic [15:0] program_select;
  logic [7:0]  selected_data;
  /* verilator lint_off UNUSEDSIGNAL */
  tri [7:0] memory_values [0:15];
  /* verilator lint_on UNUSEDSIGNAL */

  register mar (
    .clock         (clock),
    .clear         (clear),
    .write         (mar_write),
    .enable_output (1'b1),
    .data_in       (data_in),
    .data_out      (mar_data),
    .data_value    (mar_value)
  );

  decoder_4to16 decoder (
    .address (mar_data[3:0]),
    .select  (memory_select)
  );

  decoder_4to16 program_decoder (
    .address (program_address),
    .select  (program_select)
  );

  assign selected_data = program_mode ? program_data : data_in;

  genvar address;
  generate
    for (address = 0; address < 16; address++) begin : memory
      register memory_register (
        .clock         (clock),
        .clear         (clear),
        .write         ((ram_write && memory_select[address]) ||
                        (program_mode && program_write && program_select[address])),
        .enable_output (!program_mode && enable_output && memory_select[address]),
        .data_in       (selected_data),
        .data_out      (data_out),
        .data_value    (memory_values[address])
      );
    end
  endgenerate
endmodule
