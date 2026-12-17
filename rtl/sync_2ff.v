// 2 flop synchroniser for Gray pointer crossing clock domain.
// Used twice in top, once for each direction.
`timescale 1ns/1ps
module sync_2ff #(
    parameter WIDTH = 5
)(
    input  wire             clk,        // destination clock
    input  wire             rst_n,
    input  wire [WIDTH-1:0] d_in,       // Gray pointer from source domain
    output reg  [WIDTH-1:0] d_out
);
    reg [WIDTH-1:0] sync1;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin sync1 <= 0; d_out <= 0; end
        else begin sync1 <= d_in; d_out <= sync1; end
    end
endmodule
