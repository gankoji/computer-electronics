// 4-Bit Up-Counter with Asynchronous Reset
module counter (
    input  wire       clk,    // Clock input
    input  wire       rst_n,  // Active-low reset
    input  wire       enable, // Enable counting
    output reg  [3:0] count   // 4-bit counter output
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 4'b0000;
        end else if (enable) begin
            count <= count + 1'b1;
        end
    end

endmodule
