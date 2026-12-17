// Top module of async FIFO. Just connects all the small blocks.
// I split it like this so each part is easy to understand on its own:
//   fifo_mem    - the actual memory
//   wptr_full   - write pointer + full flag
//   rptr_empty  - read pointer + empty flag
//   sync_2ff    - 2 flop synchroniser (used both sides)
`timescale 1ns/1ps
module async_fifo #(
    parameter DATA_W = 32,
    parameter DEPTH  = 16,
    parameter ADDR_W = 4   // log2(DEPTH), depth should be power of 2
)(
    input  wire              wr_clk,
    input  wire              wr_rst_n,
    input  wire              wr_en,
    input  wire [DATA_W-1:0] wr_data,
    output wire              wr_full,
    input  wire              rd_clk,
    input  wire              rd_rst_n,
    input  wire              rd_en,
    output wire [DATA_W-1:0] rd_data,
    output wire              rd_empty
);
    wire [ADDR_W-1:0] wr_addr, rd_addr;
    wire [ADDR_W:0]   wr_ptr_gray, rd_ptr_gray;
    wire [ADDR_W:0]   wr_gray_sync, rd_gray_sync;

    fifo_mem #(.DATA_W(DATA_W), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_mem (
        .wr_clk(wr_clk), .wr_en(wr_en && !wr_full),
        .wr_addr(wr_addr), .wr_data(wr_data),
        .rd_clk(rd_clk), .rd_rst_n(rd_rst_n),
        .rd_en(rd_en && !rd_empty), .rd_addr(rd_addr),
        .rd_data(rd_data));

    wptr_full #(.ADDR_W(ADDR_W)) u_wptr (
        .wr_clk(wr_clk), .wr_rst_n(wr_rst_n), .wr_en(wr_en),
        .rd_ptr_gray_sync(rd_gray_sync),
        .wr_addr(wr_addr), .wr_ptr_gray(wr_ptr_gray), .wr_full(wr_full));

    rptr_empty #(.ADDR_W(ADDR_W)) u_rptr (
        .rd_clk(rd_clk), .rd_rst_n(rd_rst_n), .rd_en(rd_en),
        .wr_ptr_gray_sync(wr_gray_sync),
        .rd_addr(rd_addr), .rd_ptr_gray(rd_ptr_gray), .rd_empty(rd_empty));

    // write pointer going to read side
    sync_2ff #(.WIDTH(ADDR_W+1)) u_sync_w2r (
        .clk(rd_clk), .rst_n(rd_rst_n),
        .d_in(wr_ptr_gray), .d_out(wr_gray_sync));

    // read pointer going to write side
    sync_2ff #(.WIDTH(ADDR_W+1)) u_sync_r2w (
        .clk(wr_clk), .rst_n(wr_rst_n),
        .d_in(rd_ptr_gray), .d_out(rd_gray_sync));
endmodule
