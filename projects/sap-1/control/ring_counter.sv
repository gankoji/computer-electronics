// Six-state one-hot sequencer for the SAP-1 control section.
//
// The ring counter changes state on the falling edge so the control matrix
// has a complete half-cycle to settle before datapath registers capture on
// the following rising edge.
module ring_counter (
  input  logic       clock,
  input  logic       clear,
  input  logic       enable,
  input  logic       halt,
  output logic [5:0] timing
);
  always_ff @(negedge clock) begin
    if (clear) begin
      timing <= 6'b000001;
    end else if (enable && !halt) begin
      case (timing)
        6'b000001: timing <= 6'b000010; // T1 -> T2
        6'b000010: timing <= 6'b000100; // T2 -> T3
        6'b000100: timing <= 6'b001000; // T3 -> T4
        6'b001000: timing <= 6'b010000; // T4 -> T5
        6'b010000: timing <= 6'b100000; // T5 -> T6
        6'b100000: timing <= 6'b000001; // T6 -> T1
        default:   timing <= 6'b000001; // Recover from an invalid state
      endcase
    end
  end
endmodule
