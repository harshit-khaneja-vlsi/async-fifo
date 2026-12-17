// Asynchronous FIFO: Gray-code pointers, 2-flop synchronisers.
// Parameterised width/depth (depth must be power of 2).
`timescale 1ns/1ps
module async_fifo #(
    parameter DATA_W = 32,
    parameter DEPTH  = 16,
    parameter ADDR_W = 4   // log2(DEPTH)
)(
    input  wire              wr_clk,
    input  wire              wr_rst_n,
    input  wire              wr_en,
    input  wire [DATA_W-1:0] wr_data,
    output wire              wr_full,
    input  wire              rd_clk,
    input  wire              rd_rst_n,
    input  wire              rd_en,
    output reg  [DATA_W-1:0] rd_data,
    output wire              rd_empty
);
    reg [DATA_W-1:0] mem [0:DEPTH-1];
    reg [ADDR_W:0] wr_ptr_bin, wr_ptr_gray;
    reg [ADDR_W:0] rd_ptr_bin, rd_ptr_gray;
    reg [ADDR_W:0] wr_gray_sync1, wr_gray_sync2; // into rd domain
    reg [ADDR_W:0] rd_gray_sync1, rd_gray_sync2; // into wr domain

    wire [ADDR_W:0] wr_ptr_bin_next  = wr_ptr_bin + ((wr_en && !wr_full) ? 1 : 0);
    wire [ADDR_W:0] wr_ptr_gray_next = (wr_ptr_bin_next >> 1) ^ wr_ptr_bin_next;
    wire [ADDR_W:0] rd_ptr_bin_next  = rd_ptr_bin + ((rd_en && !rd_empty) ? 1 : 0);
    wire [ADDR_W:0] rd_ptr_gray_next = (rd_ptr_bin_next >> 1) ^ rd_ptr_bin_next;

    // Registered flags (Cummings style): full when next wr gray ==
    // synced rd gray with top two bits inverted; empty when next rd
    // gray catches synced wr gray.
    reg wr_full_r, rd_empty_r;
    assign wr_full = wr_full_r;
    assign rd_empty = rd_empty_r;
    wire wr_full_next = (wr_ptr_gray_next ==
                       {~rd_gray_sync2[ADDR_W:ADDR_W-1], rd_gray_sync2[ADDR_W-2:0]});
    wire rd_empty_next = (rd_ptr_gray_next == wr_gray_sync2);

    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_ptr_bin <= 0; wr_ptr_gray <= 0; wr_full_r <= 0;
            rd_gray_sync1 <= 0; rd_gray_sync2 <= 0;
        end else begin
            wr_ptr_bin  <= wr_ptr_bin_next;
            wr_ptr_gray <= wr_ptr_gray_next;
            wr_full_r   <= wr_full_next;
            rd_gray_sync1 <= rd_ptr_gray;
            rd_gray_sync2 <= rd_gray_sync1;
            if (wr_en && !wr_full)
                mem[wr_ptr_bin[ADDR_W-1:0]] <= wr_data;
        end
    end

    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_ptr_bin <= 0; rd_ptr_gray <= 0; rd_data <= 0; rd_empty_r <= 1;
            wr_gray_sync1 <= 0; wr_gray_sync2 <= 0;
        end else begin
            rd_ptr_bin  <= rd_ptr_bin_next;
            rd_ptr_gray <= rd_ptr_gray_next;
            rd_empty_r  <= rd_empty_next;
            wr_gray_sync1 <= wr_ptr_gray;
            wr_gray_sync2 <= wr_gray_sync1;
            if (rd_en && !rd_empty)
                rd_data <= mem[rd_ptr_bin[ADDR_W-1:0]];
        end
    end
endmodule
