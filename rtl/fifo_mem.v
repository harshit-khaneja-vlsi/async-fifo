// FIFO memory. Write side runs on wr_clk, read side on rd_clk.
// Top module already checks full/empty before giving enable here.
`timescale 1ns/1ps
module fifo_mem #(
    parameter DATA_W = 32,
    parameter DEPTH  = 16,
    parameter ADDR_W = 4
)(
    input  wire              wr_clk,
    input  wire              wr_en,      // wr_en && !wr_full
    input  wire [ADDR_W-1:0] wr_addr,
    input  wire [DATA_W-1:0] wr_data,
    input  wire              rd_clk,
    input  wire              rd_rst_n,
    input  wire              rd_en,      // rd_en && !rd_empty
    input  wire [ADDR_W-1:0] rd_addr,
    output reg  [DATA_W-1:0] rd_data
);
    reg [DATA_W-1:0] mem [0:DEPTH-1];

    always @(posedge wr_clk)
        if (wr_en) mem[wr_addr] <= wr_data;

    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n)   rd_data <= 0;
        else if (rd_en)  rd_data <= mem[rd_addr];
    end
endmodule
