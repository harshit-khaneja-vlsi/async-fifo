// Write pointer + full flag. Runs on wr_clk.
// Binary pointer is for memory address, Gray pointer is sent to
// read side. Full check: next write Gray == synced read Gray with
// top 2 bits flipped. This part took me some time to understand.
`timescale 1ns/1ps
module wptr_full #(
    parameter ADDR_W = 4
)(
    input  wire            wr_clk,
    input  wire            wr_rst_n,
    input  wire            wr_en,
    input  wire [ADDR_W:0] rd_ptr_gray_sync, // read ptr synced into wr domain
    output wire [ADDR_W-1:0] wr_addr,
    output reg  [ADDR_W:0] wr_ptr_gray,
    output wire            wr_full
);
    reg  [ADDR_W:0] wr_ptr_bin;
    reg             wr_full_r;
    wire [ADDR_W:0] wr_ptr_bin_next  = wr_ptr_bin + ((wr_en && !wr_full_r) ? 1 : 0);
    wire [ADDR_W:0] wr_ptr_gray_next = (wr_ptr_bin_next >> 1) ^ wr_ptr_bin_next;
    wire            wr_full_next = (wr_ptr_gray_next ==
                       {~rd_ptr_gray_sync[ADDR_W:ADDR_W-1],
                         rd_ptr_gray_sync[ADDR_W-2:0]});

    assign wr_addr = wr_ptr_bin[ADDR_W-1:0];
    assign wr_full = wr_full_r;

    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_ptr_bin <= 0; wr_ptr_gray <= 0; wr_full_r <= 0;
        end else begin
            wr_ptr_bin  <= wr_ptr_bin_next;
            wr_ptr_gray <= wr_ptr_gray_next;
            wr_full_r   <= wr_full_next;
        end
    end
endmodule
