// Read pointer + empty flag. Runs on rd_clk.
// Empty when next read Gray pointer becomes equal to synced
// write Gray pointer, means nothing left to read.
`timescale 1ns/1ps
module rptr_empty #(
    parameter ADDR_W = 4
)(
    input  wire            rd_clk,
    input  wire            rd_rst_n,
    input  wire            rd_en,
    input  wire [ADDR_W:0] wr_ptr_gray_sync, // write ptr synced into rd domain
    output wire [ADDR_W-1:0] rd_addr,
    output reg  [ADDR_W:0] rd_ptr_gray,
    output wire            rd_empty
);
    reg  [ADDR_W:0] rd_ptr_bin;
    reg             rd_empty_r;
    wire [ADDR_W:0] rd_ptr_bin_next  = rd_ptr_bin + ((rd_en && !rd_empty_r) ? 1 : 0);
    wire [ADDR_W:0] rd_ptr_gray_next = (rd_ptr_bin_next >> 1) ^ rd_ptr_bin_next;
    wire            rd_empty_next = (rd_ptr_gray_next == wr_ptr_gray_sync);

    assign rd_addr  = rd_ptr_bin[ADDR_W-1:0];
    assign rd_empty = rd_empty_r;

    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_ptr_bin <= 0; rd_ptr_gray <= 0; rd_empty_r <= 1;
        end else begin
            rd_ptr_bin  <= rd_ptr_bin_next;
            rd_ptr_gray <= rd_ptr_gray_next;
            rd_empty_r  <= rd_empty_next;
        end
    end
endmodule
