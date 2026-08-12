// ============================================================================
// Async FIFO for Clock Domain Crossing
// ============================================================================
// Transfers data safely between sample_clk (write) and par_clk (read).
// Uses gray-code pointers synchronized across domains.
//
// Depth: 4 entries (2-bit address) — small enough for SERDES latency,
//        large enough to absorb jitter between clock domains.
//
// Width: parameterizable DATA_W (default 10 for decoded symbols)
// ============================================================================

module cdc_fifo #(
    parameter DATA_W = 10,
    parameter DEPTH  = 4,
    parameter ADDR_W = 2    // log2(DEPTH)
)(
    // Write side (sample_clk domain)
    input  wire              wr_clk,
    input  wire              wr_rst_n,
    input  wire              wr_en,
    input  wire [DATA_W-1:0] wr_data,
    output wire              wr_full,
    output wire              wr_half,   // occupancy >= DEPTH/2 (write domain)

    // Read side (par_clk domain)
    input  wire              rd_clk,
    input  wire              rd_rst_n,
    input  wire              rd_en,
    output wire [DATA_W-1:0] rd_data,
    output wire              rd_empty
);

    // ========================================================================
    // Memory
    // ========================================================================
    reg [DATA_W-1:0] mem [0:DEPTH-1];

    // ========================================================================
    // Write pointer (wr_clk domain)
    // ========================================================================
    reg [ADDR_W:0] wr_ptr_bin;  // Extra bit for full/empty detection
    wire [ADDR_W:0] wr_ptr_gray;
    wire [ADDR_W-1:0] wr_addr = wr_ptr_bin[ADDR_W-1:0];

    // Binary to gray conversion
    assign wr_ptr_gray = wr_ptr_bin ^ (wr_ptr_bin >> 1);

    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_ptr_bin <= {(ADDR_W+1){1'b0}};
        end else if (wr_en && !wr_full) begin
            wr_ptr_bin <= wr_ptr_bin + 1'b1;
        end
    end

    // Write data
    always @(posedge wr_clk) begin
        if (wr_en && !wr_full) begin
            mem[wr_addr] <= wr_data;
        end
    end

    // ========================================================================
    // Read pointer (rd_clk domain)
    // ========================================================================
    reg [ADDR_W:0] rd_ptr_bin;
    wire [ADDR_W:0] rd_ptr_gray;
    wire [ADDR_W-1:0] rd_addr = rd_ptr_bin[ADDR_W-1:0];

    assign rd_ptr_gray = rd_ptr_bin ^ (rd_ptr_bin >> 1);

    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_ptr_bin <= {(ADDR_W+1){1'b0}};
        end else if (rd_en && !rd_empty) begin
            rd_ptr_bin <= rd_ptr_bin + 1'b1;
        end
    end

    // Read data (combinational read)
    assign rd_data = mem[rd_addr];

    // ========================================================================
    // Synchronize write pointer to read domain (2-FF synchronizer)
    // ========================================================================
    reg [ADDR_W:0] wr_ptr_gray_rd1, wr_ptr_gray_rd2;

    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            wr_ptr_gray_rd1 <= {(ADDR_W+1){1'b0}};
            wr_ptr_gray_rd2 <= {(ADDR_W+1){1'b0}};
        end else begin
            wr_ptr_gray_rd1 <= wr_ptr_gray;
            wr_ptr_gray_rd2 <= wr_ptr_gray_rd1;
        end
    end

    // ========================================================================
    // Synchronize read pointer to write domain (2-FF synchronizer)
    // ========================================================================
    reg [ADDR_W:0] rd_ptr_gray_wr1, rd_ptr_gray_wr2;

    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            rd_ptr_gray_wr1 <= {(ADDR_W+1){1'b0}};
            rd_ptr_gray_wr2 <= {(ADDR_W+1){1'b0}};
        end else begin
            rd_ptr_gray_wr1 <= rd_ptr_gray;
            rd_ptr_gray_wr2 <= rd_ptr_gray_wr1;
        end
    end

    // ========================================================================
    // Full and empty flags
    // ========================================================================
    // Full: write pointer has wrapped and caught up to read pointer
    // In gray code: MSB and MSB-1 differ, rest are equal
    assign wr_full = (wr_ptr_gray == {~rd_ptr_gray_wr2[ADDR_W:ADDR_W-1],
                                        rd_ptr_gray_wr2[ADDR_W-2:0]});

    // Occupancy seen from the write side (conservative: rd pointer is
    // sync-delayed, so this can only over-estimate fullness -- safe).
    function [ADDR_W:0] gray2bin;
        input [ADDR_W:0] g;
        integer i;
        begin
            gray2bin[ADDR_W] = g[ADDR_W];
            for (i = ADDR_W-1; i >= 0; i = i-1)
                gray2bin[i] = g[i] ^ gray2bin[i+1];
        end
    endfunction
    wire [ADDR_W:0] rd_ptr_bin_wr = gray2bin(rd_ptr_gray_wr2);
    wire [ADDR_W:0] occupancy_wr  = wr_ptr_bin - rd_ptr_bin_wr;
    assign wr_half = (occupancy_wr >= (DEPTH/2));

    // Empty: pointers are equal
    assign rd_empty = (rd_ptr_gray == wr_ptr_gray_rd2);

endmodule