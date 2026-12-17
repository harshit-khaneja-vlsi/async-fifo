// Self-checking TB: scoreboard queue, constrained-random stimulus,
// manual functional-coverage bins (full/empty/wrap/concurrent r+w).
`timescale 1ns/1ps
module tb_async_fifo;
    localparam DATA_W = 32, DEPTH = 16;
    reg wr_clk=0, rd_clk=0, wr_rst_n=0, rd_rst_n=0, wr_en=0, rd_en=0;
    reg [DATA_W-1:0] wr_data=0;
    wire [DATA_W-1:0] rd_data;
    wire wr_full, rd_empty;
    async_fifo #(.DATA_W(DATA_W), .DEPTH(DEPTH), .ADDR_W(4)) dut (
        .wr_clk(wr_clk), .wr_rst_n(wr_rst_n), .wr_en(wr_en), .wr_data(wr_data),
        .wr_full(wr_full), .rd_clk(rd_clk), .rd_rst_n(rd_rst_n), .rd_en(rd_en),
        .rd_data(rd_data), .rd_empty(rd_empty));
    always #5  wr_clk = ~wr_clk;   // 100 MHz write
    always #7  rd_clk = ~rd_clk;   // ~71 MHz read (async ratio)

    reg [DATA_W-1:0] exp_q [0:8191];
    integer q_head=0, q_tail=0, errors=0, checks=0, writes=0, reads=0;
    integer seed = 32'hC0FFEE;
    // coverage bins
    reg cov_full=0, cov_empty=0, cov_wrap=0, cov_concurrent=0, cov_wr_when_full=0, cov_rd_when_empty=0;
    integer wr_count_total=0;
    reg rd_pending=0; reg [DATA_W-1:0] rd_expected;

    // Capture accepted writes
    always @(posedge wr_clk) begin
        if (wr_rst_n && wr_en && !wr_full) begin
            exp_q[q_tail] = wr_data; q_tail = q_tail + 1; writes = writes + 1;
            wr_count_total = wr_count_total + 1;
            if (wr_count_total > DEPTH) cov_wrap = 1;
        end
        if (wr_full) cov_full = 1;
        if (wr_en && wr_full) cov_wr_when_full = 1;
        if (wr_en && rd_en) cov_concurrent = 1;
    end
    // Check reads one cycle after accepted rd_en (registered rd_data)
    always @(posedge rd_clk) begin
        if (rd_pending) begin
            checks = checks + 1;
            if (rd_data !== rd_expected) begin
                errors = errors + 1;
                $display("MISMATCH exp=%h got=%h t=%0t", rd_expected, rd_data, $time);
            end
            rd_pending = 0;
        end
        if (rd_rst_n && rd_en && !rd_empty) begin
            rd_expected = exp_q[q_head]; q_head = q_head + 1;
            reads = reads + 1; rd_pending = 1;
        end
        if (rd_empty) cov_empty = 1;
        if (rd_en && rd_empty) cov_rd_when_empty = 1;
    end

    integer i, cov_hit;
    initial begin
        $dumpfile("async_fifo.vcd"); $dumpvars(0, tb_async_fifo);
        #30 wr_rst_n = 1; rd_rst_n = 1;
        // Phase 1: fill to full (attempt DEPTH+4 writes, no reads)
        for (i=0;i<DEPTH+4;i=i+1) begin
            @(negedge wr_clk); wr_en=1; wr_data=32'hA000_0000+i;
        end
        @(negedge wr_clk); wr_en=0;
        #100;
        // Phase 2: drain to empty (attempt extra reads)
        for (i=0;i<DEPTH+4;i=i+1) begin @(negedge rd_clk); rd_en=1; end
        @(negedge rd_clk); rd_en=0;
        #100;
        // Phase 3: constrained-random concurrent traffic, 2000 cycles
        fork
            begin : wr_thread
                integer j;
                for (j=0;j<2000;j=j+1) begin
                    @(negedge wr_clk);
                    wr_en   = ($random(seed) % 100) < 70;
                    wr_data = $random(seed);
                end
                @(negedge wr_clk); wr_en=0;
            end
            begin : rd_thread
                integer j;
                for (j=0;j<1400;j=j+1) begin
                    @(negedge rd_clk);
                    rd_en = ($random(seed) % 100) < 65;
                end
                @(negedge rd_clk); rd_en=0;
            end
        join
        // Phase 4: drain remainder
        repeat (40) begin @(negedge rd_clk); rd_en=1; end
        @(negedge rd_clk); rd_en=0;
        #200;
        cov_hit = cov_full+cov_empty+cov_wrap+cov_concurrent+cov_wr_when_full+cov_rd_when_empty;
        $display("RESULT writes=%0d reads=%0d checks=%0d errors=%0d queued_left=%0d",
                 writes, reads, checks, errors, q_tail-q_head);
        $display("COVERAGE bins_hit=%0d/6 pct=%0d full=%0d empty=%0d wrap=%0d concurrent=%0d wr_full=%0d rd_empty=%0d",
                 cov_hit, cov_hit*100/6, cov_full, cov_empty, cov_wrap,
                 cov_concurrent, cov_wr_when_full, cov_rd_when_empty);
        if (errors==0 && checks>100) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
    initial begin #2000000; $display("TIMEOUT"); $finish; end
endmodule
