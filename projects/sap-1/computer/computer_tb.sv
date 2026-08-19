module computer_tb;
  logic       clock;
  logic       clear;
  logic       program_mode;
  logic       program_write;
  logic [3:0] program_address;
  logic [7:0] program_data;
  logic       halted;
  logic [5:0] timing;
  tri   [7:0] bus;
  logic [3:0] pc_value;
  logic [7:0] mar_value;
  logic [7:0] instruction_value;
  logic [7:0] accumulator_value;
  logic [7:0] b_value;
  logic [7:0] output_value;

  computer uut (
    .clock           (clock),
    .clear           (clear),
    .program_mode    (program_mode),
    .program_write   (program_write),
    .program_address (program_address),
    .program_data    (program_data),
    .halted          (halted),
    .timing          (timing),
    .bus             (bus),
    .pc_value        (pc_value),
    .mar_value       (mar_value),
    .instruction_value (instruction_value),
    .accumulator_value  (accumulator_value),
    .b_value            (b_value),
    .output_value       (output_value)
  );

  always #5 clock = ~clock;

  task automatic program_byte(input logic [3:0] address,
                              input logic [7:0] data);
    begin
      program_address = address;
      program_data = data;
      program_write = 1'b1;
      @(posedge clock);
      #1;
    end
  endtask

  initial begin
    $dumpfile("build/dump.fst");
    $dumpvars(0, computer_tb);

    clock = 1'b0;
    clear = 1'b1;
    program_mode = 1'b0;
    program_write = 1'b0;
    program_address = 4'b0;
    program_data = 8'b0;

    // Hold reset across both clock edges so every datapath register and the
    // falling-edge ring counter are initialized.
    @(posedge clock);
    @(negedge clock);
    #1;
    assert (timing === 6'b000001)
      else $fatal(1, "FAIL: reset did not initialize timing to T1");
    assert (pc_value === 4'h0 && accumulator_value === 8'h00 &&
            b_value === 8'h00 && output_value === 8'h00)
      else $fatal(1, "FAIL: reset did not clear datapath registers");

    clear = 1'b0;

    // Program: 16 + 7 - 5 = 18.
    // 0: LDA E, 1: ADD F, 2: SUB D, 3: OUT, 4: HLT.
    program_mode = 1'b1;
    program_byte(4'h0, 8'h0E);
    program_byte(4'h1, 8'h1F);
    program_byte(4'h2, 8'h2D);
    program_byte(4'h3, 8'hE0);
    program_byte(4'h4, 8'hF0);
    program_byte(4'hD, 8'h05);
    program_byte(4'hE, 8'h10);
    program_byte(4'hF, 8'h07);
    program_write = 1'b0;

    // Programming mode holds the sequencer at T1 and prevents the CPU from
    // driving or sampling the bus while RAM is being written.
    assert (timing === 6'b000001)
      else $fatal(1, "FAIL: programming mode moved the control sequencer");
    program_mode = 1'b0;

    // Allow at most 100 rising edges for the five-instruction program.
    // HLT should be decoded while fetching address 4.
    for (int cycle = 0; cycle < 100; cycle++) begin
      @(posedge clock);
      #1;
      if (halted) begin
        break;
      end
    end

    assert (halted)
      else $fatal(1, "FAIL: program did not halt within 100 clock cycles");
    assert (output_value === 8'h12)
      else $fatal(1, "FAIL: expected OUT=12, got %h", output_value);
    assert (accumulator_value === 8'h12)
      else $fatal(1, "FAIL: expected accumulator=12, got %h", accumulator_value);
    assert (b_value === 8'h05)
      else $fatal(1, "FAIL: expected B=05, got %h", b_value);
    assert (pc_value === 4'h5)
      else $fatal(1, "FAIL: expected PC=5 after HLT fetch, got %h", pc_value);
    assert (instruction_value === 8'hF0 && mar_value === 8'h04)
      else $fatal(1, "FAIL: expected HLT at MAR=04, got IR=%h MAR=%h",
                  instruction_value, mar_value);
    assert (timing === 6'b000100 && bus === 8'hF0)
      else $fatal(1, "FAIL: expected halted T3 bus=F0, got timing=%b bus=%h",
                  timing, bus);

    $display("PASS: complete SAP-1 program produced 16 + 7 - 5 = 18");
    $finish;
  end
endmodule
