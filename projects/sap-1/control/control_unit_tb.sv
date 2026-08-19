module control_unit_tb;
  logic       clock;
  logic       clear;
  logic       enable;
  logic [3:0] opcode;
  logic [5:0] timing;
  logic       halt;
  logic       pc_enable_output;
  logic       pc_increment;
  logic       mar_write;
  logic       ram_enable_output;
  logic       ir_write;
  logic       ir_enable_output;
  logic       accumulator_write;
  logic       accumulator_enable_output;
  logic       b_write;
  logic       alu_enable_output;
  logic       alu_subtract;
  logic       output_write;

  control_unit uut (
    .clock                       (clock),
    .clear                       (clear),
    .enable                      (enable),
    .opcode                      (opcode),
    .timing                      (timing),
    .halt                        (halt),
    .pc_enable_output            (pc_enable_output),
    .pc_increment                (pc_increment),
    .mar_write                   (mar_write),
    .ram_enable_output           (ram_enable_output),
    .ir_write                    (ir_write),
    .ir_enable_output            (ir_enable_output),
    .accumulator_write           (accumulator_write),
    .accumulator_enable_output   (accumulator_enable_output),
    .b_write                     (b_write),
    .alu_enable_output           (alu_enable_output),
    .alu_subtract                (alu_subtract),
    .output_write                (output_write)
  );

  // The ring counter advances on falling edges.  This task advances from the
  // currently observed state to the next state and returns at a rising edge,
  // where the datapath would capture any active write signals.
  task automatic advance_timing;
    begin
      #1 clock = 1'b0;
      #1 clock = 1'b1;
      #1;
    end
  endtask

  // Assert the common fetch controls for a timing state.
  task automatic expect_fetch_state(input logic [5:0] expected_timing);
    begin
      assert (timing === expected_timing)
        else $fatal(1, "FAIL: expected timing %b, got %b", expected_timing, timing);
    end
  endtask

  initial begin
    $dumpfile("build/dump.fst");
    $dumpvars(0, control_unit_tb);

    clock = 1'b1;
    clear = 1'b1;
    enable = 1'b1;
    opcode = 4'h0;

    // Synchronous-to-the-ring-counter clear initializes the one-hot state to
    // T1.  Clear is sampled on the falling edge in this implementation.
    #1 clock = 1'b0;
    #1 clock = 1'b1;
    clear = 1'b0;
    #1;
    expect_fetch_state(6'b000001);
    assert (pc_enable_output && mar_write &&
            !pc_increment && !ram_enable_output && !ir_write)
      else $fatal(1, "FAIL: T1 fetch controls are incorrect");

    // T2: increment the program counter only.
    advance_timing();
    expect_fetch_state(6'b000010);
    assert (pc_increment &&
            !pc_enable_output && !mar_write && !ram_enable_output && !ir_write)
      else $fatal(1, "FAIL: T2 fetch controls are incorrect");

    // T3: place RAM contents on the bus and load the instruction register.
    advance_timing();
    expect_fetch_state(6'b000100);
    assert (ram_enable_output && ir_write &&
            !pc_enable_output && !pc_increment && !mar_write)
      else $fatal(1, "FAIL: T3 fetch controls are incorrect");

    // LDA: T4 loads the operand address into MAR, then T5 loads A from RAM.
    advance_timing();
    expect_fetch_state(6'b001000);
    assert (ir_enable_output && mar_write &&
            !ram_enable_output && !accumulator_write)
      else $fatal(1, "FAIL: LDA T4 controls are incorrect");
    advance_timing();
    expect_fetch_state(6'b010000);
    assert (ram_enable_output && accumulator_write &&
            !b_write && !alu_enable_output)
      else $fatal(1, "FAIL: LDA T5 controls are incorrect");
    advance_timing();
    expect_fetch_state(6'b100000);
    assert (!pc_enable_output && !mar_write && !ram_enable_output &&
            !ir_write && !accumulator_write && !b_write &&
            !alu_enable_output)
      else $fatal(1, "FAIL: LDA T6 should be idle");

    // ADD execution: operand address, B load, then ALU result into A.
    opcode = 4'h1;
    advance_timing(); // T1
    advance_timing(); // T2
    advance_timing(); // T3
    advance_timing(); // T4
    assert (ir_enable_output && mar_write)
      else $fatal(1, "FAIL: ADD T4 controls are incorrect");
    advance_timing(); // T5
    assert (ram_enable_output && b_write && !accumulator_write)
      else $fatal(1, "FAIL: ADD T5 controls are incorrect");
    advance_timing(); // T6
    assert (alu_enable_output && accumulator_write && !alu_subtract)
      else $fatal(1, "FAIL: ADD T6 controls are incorrect");

    // SUB uses the same T4/T5 path as ADD, but selects subtraction at T6.
    opcode = 4'h2;
    advance_timing(); // T1
    advance_timing(); // T2
    advance_timing(); // T3
    advance_timing(); // T4
    advance_timing(); // T5
    advance_timing(); // T6
    assert (alu_enable_output && accumulator_write && alu_subtract)
      else $fatal(1, "FAIL: SUB T6 controls are incorrect");

    // OUT drives A onto the bus and captures it in the output register at T4.
    opcode = 4'hE;
    advance_timing(); // T1
    advance_timing(); // T2
    advance_timing(); // T3
    advance_timing(); // T4
    assert (accumulator_enable_output && output_write &&
            !ram_enable_output && !alu_enable_output)
      else $fatal(1, "FAIL: OUT T4 controls are incorrect");

    // Invalid opcodes are safe: fetch remains active, but no execution
    // control is asserted in T4-T6.
    opcode = 4'h3;
    advance_timing(); // T5
    advance_timing(); // T6
    advance_timing(); // T1
    advance_timing(); // T2
    advance_timing(); // T3
    advance_timing(); // T4
    assert (!ir_enable_output && !mar_write && !ram_enable_output &&
            !accumulator_write && !b_write && !alu_enable_output &&
            !output_write)
      else $fatal(1, "FAIL: invalid opcode asserted execution controls");

    // Move to T3, modeling the point at which the instruction register would
    // have just loaded a HLT opcode.  Once HLT is present, the ring counter
    // holds T3 and exposes halt without enabling any bus driver.
    advance_timing(); // T5
    advance_timing(); // T6
    advance_timing(); // T1
    advance_timing(); // T2
    advance_timing(); // T3
    opcode = 4'hF;
    #1;
    assert (halt)
      else $fatal(1, "FAIL: HLT opcode did not assert halt");
    advance_timing();
    expect_fetch_state(6'b000100);
    assert (halt && ram_enable_output && ir_write &&
            !pc_enable_output && !pc_increment && !mar_write &&
            !ir_enable_output && !accumulator_write && !b_write &&
            !alu_enable_output)
      else $fatal(1, "FAIL: HLT did not hold the sequencer safely");

    $display("PASS: ring counter, instruction decoder, control matrix, and HLT behavior");
    $finish;
  end
endmodule
